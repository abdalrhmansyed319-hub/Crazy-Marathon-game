#!/usr/bin/env python3
"""Experimental, reversible glTF region-to-joint weight transfer. Not an auto-rigger.

Only a single mesh primitive, one skin, float weights and byte joints are
supported. Region is model-space axis-aligned box with inward linear feather.
Output MUST be a new GLB. No skeleton, geometry, material or animation edits.
"""
import argparse,json,sys
from pathlib import Path
import numpy as np
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT/'tools/gltf'))
import toast_pipeline as gltf

def transfer(source, config, output):
 source=source.resolve(strict=True);output=output.resolve();cfg=json.loads(config.read_text())
 if output.exists() or output.suffix.lower()!='.glb':raise ValueError('Output must be a new GLB; never overwrite files')
 raw=source.read_bytes();doc,binary=gltf.read_glb(raw)
 if len(doc['meshes'])!=1 or len(doc['meshes'][0]['primitives'])!=1 or len(doc['skins'])!=1:raise ValueError('Requires one mesh primitive and one skin')
 if cfg.get('source_sha256') and gltf.sha(raw)!=cfg['source_sha256']:raise ValueError('Input hash does not match configuration')
 prim=doc['meshes'][0]['primitives'][0];attrs=prim['attributes'];jointacc=doc['accessors'][attrs['JOINTS_0']];weightacc=doc['accessors'][attrs['WEIGHTS_0']]
 if jointacc['componentType']!=5121 or weightacc['componentType']!=5126:raise ValueError('Requires unsigned byte joints and float weights')
 names=[doc['nodes'][n].get('name') for n in doc['skins'][0]['joints']]
 if any(not n for n in names) or len(set(names))!=len(names):raise ValueError('Duplicate or unnamed joints')
 target=names.index(cfg['target_joint']);donors=[names.index(n) for n in cfg['source_joints']];protected=[names.index(n) for n in cfg.get('protected_joints',[])]
 if target in donors or len(donors)!=len(set(donors)) or set(protected)&set(donors):raise ValueError('Invalid target, donors or protected joints')
 p=np.array(gltf.accessor(doc,binary,attrs['POSITION']),dtype=np.float64);ids=np.array(gltf.accessor(doc,binary,attrs['JOINTS_0']),dtype=np.uint8);ws=np.array(gltf.accessor(doc,binary,attrs['WEIGHTS_0']),dtype=np.float64)
 if len(p)!=len(ids) or len(p)!=len(ws) or not np.isfinite(ws).all() or np.any(ws<0) or np.max(abs(ws.sum(axis=1)-1))>1e-5 or np.any(ids>=len(names)):raise ValueError('Input skin invalid')
 lo=np.array(cfg['box_min'],float);hi=np.array(cfg['box_max'],float);feather=np.array(cfg['feather'],float)
 if lo.shape!=(3,) or hi.shape!=(3,) or feather.shape!=(3,) or not np.isfinite([lo,hi,feather]).all() or np.any(hi<=lo) or np.any(feather<=0):raise ValueError('Invalid AABB/feather')
 strength=float(cfg.get('strength',1))
 if not 0<=strength<=1:raise ValueError('Invalid strength')
 factor=np.min(np.clip(np.minimum(p-lo,hi-p)/feather,0,1),axis=1)*strength
 oldi=ids.copy();oldw=ws.copy(); dropped=0.; changed=[]
 for k in np.flatnonzero(factor>0):
  masses={}
  for joint,weight in zip(ids[k],ws[k]):
   if weight>0:masses[int(joint)]=masses.get(int(joint),0)+float(weight)
  total=sum(masses.get(d,0) for d in donors)*factor[k]
  if total<=1e-12:continue
  for d in donors:
   if d in masses:masses[d]*=1-factor[k]
  masses[target]=masses.get(target,0)+total
  chosen=sorted(((j,w) for j,w in masses.items() if w>1e-12),key=lambda item:(-item[1],item[0]))
  # Preserve specified joints exactly (e.g. the approved Idle joint). If the
  # transfer introduces a fifth slot, merge the smallest remaining donor into
  # the target instead of normalizing away unrelated protected weights.
  while len(chosen)>4:
   donor_slots=[i for i,(j,_) in enumerate(chosen) if j in donors]
   if not donor_slots:raise ValueError('Cannot preserve protected influences within four slots')
   remove=min(donor_slots,key=lambda i:chosen[i][1]);_,overflow=chosen.pop(remove);dropped+=overflow
   for i,(j,w) in enumerate(chosen):
    if j==target:chosen[i]=(j,w+overflow);break
  chosen.sort(key=lambda item:(-item[1],item[0]));scale=sum(w for _,w in chosen)
  ids[k]=0;ws[k]=0
  for i,(j,w) in enumerate(chosen):ids[k,i]=j;ws[k,i]=w/scale
  changed.append(int(k))
 if not changed:raise ValueError('No weighted vertices affected; no output written')
 out=bytearray(binary)
 # Refuse aliased views, sparse accessors and non-primary buffers. Overwriting
 # an apparently dedicated view could otherwise corrupt geometry or images.
 edited_views={jointacc['bufferView'],weightacc['bufferView']}
 if len(edited_views)!=2:raise ValueError('Joint and weight views alias')
 for ai,acc in enumerate(doc['accessors']):
  if acc.get('sparse'):raise ValueError('Sparse accessors unsupported')
  if acc.get('bufferView') in edited_views and ai not in (attrs['JOINTS_0'],attrs['WEIGHTS_0']):raise ValueError('Edited bufferView is shared')
 for vi in edited_views:
  view=doc['bufferViews'][vi];start=view.get('byteOffset',0);end=start+view['byteLength']
  if view.get('buffer',0)!=0 or start<0 or end>len(binary):raise ValueError('Invalid edited buffer bounds')
  for oi,other in enumerate(doc['bufferViews']):
   if oi==vi or other.get('buffer',0)!=0:continue
   a=other.get('byteOffset',0);b=a+other['byteLength']
   if start<b and a<end:raise ValueError('Edited bufferView overlaps another view')
 for accessor,data in [(jointacc,ids.tobytes()),(weightacc,ws.astype('<f4').tobytes())]:
  view=doc['bufferViews'][accessor['bufferView']]
  if view.get('byteStride') not in (None, 4 if accessor is jointacc else 16) or accessor.get('byteOffset',0)!=0 or view['byteLength']!=len(data):raise ValueError('Unsupported shared/interleaved accessor')
  start=view.get('byteOffset',0);out[start:start+len(data)]=data
 output.parent.mkdir(parents=True,exist_ok=True);result=gltf.serialize(doc,bytes(out));output.write_bytes(result)
 return {'input_sha256':gltf.sha(raw),'output_sha256':gltf.sha(result),'changed_vertices':len(changed),'mean_region_factor':float(factor[changed].mean()),'donor_weight_merged_due_to_four_slot_limit':dropped,'max_vertex_weight_change':float(np.max(np.abs(ws-oldw))),'warning':'EXPERIMENTAL: no visual quality, topology or animation acceptance implied.'}

def main():
 p=argparse.ArgumentParser();p.add_argument('--source',type=Path,required=True);p.add_argument('--config',type=Path,required=True);p.add_argument('--output',type=Path,required=True);args=p.parse_args();print(json.dumps(transfer(args.source,args.config,args.output),indent=2))
if __name__=='__main__':main()
