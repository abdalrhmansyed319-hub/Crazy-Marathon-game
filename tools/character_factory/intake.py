#!/usr/bin/env python3
"""Read-only GLB/glTF inventory and conservative risk triage, not anatomy inference."""
import argparse,base64,hashlib,json,urllib.parse
from pathlib import Path
import numpy as np
import trimesh
from pygltflib import GLTF2

DTYPES={5120:'i1',5121:'u1',5122:'<i2',5123:'<u2',5125:'<u4',5126:'<f4'}
DIMS={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}

def inspect(path):
 path=path.resolve(strict=True)
 if path.suffix.lower() not in ('.glb','.gltf'):raise ValueError('Expected GLB or glTF')
 raw=path.read_bytes();g=GLTF2().load(str(path));buffers=[]
 for b in g.buffers:
  if not b.uri:
   v=g.binary_blob()
   if v is None:raise ValueError('Buffer has no URI and no GLB binary chunk')
  elif b.uri.startswith('data:'):
   header,sep,body=b.uri.partition(',')
   if not sep:raise ValueError('Invalid data URI')
   v=base64.b64decode(body,validate=True) if ';base64' in header else urllib.parse.unquote_to_bytes(body)
  else:
   uri=urllib.parse.urlsplit(b.uri)
   if uri.scheme or uri.netloc or uri.query or uri.fragment:raise ValueError('Remote or malformed buffer URI is not allowed')
   bp=(path.parent/urllib.parse.unquote(uri.path)).resolve()
   if not bp.is_relative_to(path.parent):raise ValueError('External buffer outside model directory')
   v=bp.read_bytes()
  if len(v)<b.byteLength:raise ValueError('Buffer shorter than declared')
  buffers.append(v)
 def accessor(i):
  a=g.accessors[i]
  if a.sparse is not None or a.bufferView is None:raise ValueError('Sparse or unbacked accessor unsupported')
  if a.componentType not in DTYPES or a.type not in DIMS:raise ValueError('Unsupported accessor type')
  view=g.bufferViews[a.bufferView];dt=np.dtype(DTYPES[a.componentType]);dim=DIMS[a.type];stride=view.byteStride or dt.itemsize*dim;offset=(view.byteOffset or 0)+(a.byteOffset or 0)
  if stride<dt.itemsize*dim or (a.count and (a.byteOffset or 0)+(a.count-1)*stride+dt.itemsize*dim>view.byteLength):raise ValueError('Invalid accessor bounds or stride')
  arr=np.ndarray((a.count,dim),dtype=dt,buffer=buffers[view.buffer],offset=offset,strides=(stride,dt.itemsize)).astype(np.float64)
  if a.normalized:
   if a.componentType in (5121,5123):arr/=np.iinfo(dt).max
   elif a.componentType in (5120,5122):arr=np.maximum(arr/np.iinfo(dt).max,-1)
  return arr
 scene=trimesh.load(str(path),force='scene',process=False)
 bounds=scene.bounds.tolist() if scene.bounds is not None else None
 mats=len(g.materials or []); meshes=[];risks=[];skin_summaries=[]
 for i,m in enumerate(g.meshes or []):
  prims=[]
  for prim in m.primitives:
   attrs=prim.attributes;pos=getattr(attrs,'POSITION',None);rec={'vertices':g.accessors[pos].count if pos is not None else 0,'mode':prim.mode,'material':prim.material,'has_joints':getattr(attrs,'JOINTS_0',None) is not None,'has_weights':getattr(attrs,'WEIGHTS_0',None) is not None,'has_normals':getattr(attrs,'NORMAL',None) is not None,'has_uv':getattr(attrs,'TEXCOORD_0',None) is not None}
   idx=prim.indices;rec['indices']=g.accessors[idx].count if idx is not None else None
   if rec['has_weights'] and rec['has_joints']:
    try:
     w=accessor(attrs.WEIGHTS_0);j=accessor(attrs.JOINTS_0);s=w.sum(axis=1);rec['skin_stats']={'joint_slots':int(j.shape[1]),'weight_min':float(w.min()),'weight_sum_min':float(s.min()),'weight_sum_max':float(s.max()),'invalid_sums':int((abs(s-1)>1e-4).sum()),'max_joint_index':int(j.max())}
     if np.any(~np.isfinite(w)) or (s<=0).any() or (w<0).any():risks.append(f'mesh {i} has invalid skin weights')
    except (ValueError,IndexError) as e:rec['skin_stats_error']=str(e);risks.append(f'mesh {i} weights could not be validated')
   elif rec['has_weights'] != rec['has_joints']:risks.append(f'mesh {i} has incomplete skin attributes')
   prims.append(rec)
  meshes.append({'name':m.name,'primitives':prims})
 parents={}
 for i,node in enumerate(g.nodes or []):
  for c in node.children or []:
   if c in parents:risks.append(f'node {c} has multiple parents')
   parents[c]=i
 for i,skin in enumerate(g.skins or []):
  js=skin.joints or [];skin_summaries.append({'index':i,'name':skin.name,'joint_count':len(js),'inverse_bind_accessor':skin.inverseBindMatrices,'joints':[{'skin_index':k,'node_index':n,'name':g.nodes[n].name,'parent_index':parents.get(n),'translation':g.nodes[n].translation,'rotation':g.nodes[n].rotation,'scale':g.nodes[n].scale,'matrix':g.nodes[n].matrix} for k,n in enumerate(js)]})
 animations=[]
 for a in g.animations or []:
  animation={'name':a.name,'channels':len(a.channels),'invalid_targets':0,'timing_errors':0,'nonfinite_values':0}
  for ch in a.channels:
   if ch.target is None or ch.target.node is None or ch.target.node>=len(g.nodes or []) or ch.sampler is None or ch.sampler>=len(a.samplers):animation['invalid_targets']+=1;continue
   sam=a.samplers[ch.sampler]
   try:
    t=accessor(sam.input).reshape(-1);v=accessor(sam.output)
    if not np.isfinite(t).all() or (len(t)>1 and np.any(np.diff(t)<=0)):animation['timing_errors']+=1
    if not np.isfinite(v).all():animation['nonfinite_values']+=1
   except (ValueError,IndexError):animation['timing_errors']+=1
  animations.append(animation)
 # bbox and skin presence cannot establish anatomical type, forward axis or pose.
 return {'schema_version':1,'source_file':path.name,'sha256':hashlib.sha256(raw).hexdigest(),'format':path.suffix.lower(),'mesh_count':len(meshes),'meshes':meshes,'materials':mats,'images':len(g.images or []),'textures':len(g.textures or []),'nodes':len(g.nodes or []),'skins':skin_summaries,'animations':animations,'scene_bounds':bounds,'coordinate_convention':'glTF Y-up; model facing direction not inferred', 'classification':{'archetype':'unknown','confidence':'unknown','rig_state':'skinned' if skin_summaries else ('unskinned_node_animated' if animations else 'unskinned_no_animation'), 'reason':'Skin absence does not prove absence of a node-based rig; anatomy is unknown and rig generation is unsupported.'},'risks':risks,'status':'inspection only; not a quality or production approval'}

def main():
 p=argparse.ArgumentParser();p.add_argument('input',type=Path);p.add_argument('--output',type=Path,required=True);a=p.parse_args();dest=a.output.resolve()
 if dest.exists() or dest.suffix.lower()!='.json':raise ValueError('Output must be a new JSON file')
 result=inspect(a.input);dest.parent.mkdir(parents=True,exist_ok=True);dest.write_text(json.dumps(result,indent=2)+'\n');print('Wrote read-only inspection:',dest)
if __name__=='__main__':main()
