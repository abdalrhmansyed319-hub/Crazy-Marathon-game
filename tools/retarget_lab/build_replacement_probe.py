#!/usr/bin/env python3
"""Experimental replacement hierarchy for diagnostics only; never overwrite an asset."""
import json,sys,struct
from pathlib import Path
import numpy as np
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT/'tools/gltf'))
import toast_pipeline as g
if len(sys.argv)!=2:raise SystemExit('Usage: build_replacement_probe.py NEW_FILE.glb')
out=Path(sys.argv[1]).resolve()
if out.exists() or out.suffix.lower()!='.glb':raise SystemExit('Output must be a new GLB')
original=(ROOT/'google_drive/super Toast character.glb').read_bytes()
if g.sha(original)!=g.EXPECTED_SHA:raise ValueError('Source hash mismatch')
base=(ROOT/'godot/assets/toast_skin_repair_diagnostic_unapproved.glb').read_bytes()
if g.sha(base) != 'e6d4f532641cac52c915fb818a0c5f036e9d2f2856938fcfaf1df4e638980df9': raise ValueError('Unexpected partial-repair input hash')
doc,raw=g.read_glb(base);old,raw0=g.read_glb(original)
if doc!=old:raise ValueError('Unexpected prior skin candidate metadata')
probe=json.loads((ROOT/'docs/milestone_01_1_rig_probe.json').read_text()); loc={x['name']:np.array(x['joint_position_world']) for x in probe['joints']}
# Spatial candidates, not anatomically confirmed; source skin weights are remapped.
# Each tuple: new name, parent name, position source, old direct-weight bones.
spec=[('Root',None,'Bone_000',['Bone_000']),('Pelvis','Root','Bone_001',['Bone_001']),('Torso','Pelvis','Bone_005',['Bone_005','Bone_004']),('Chest','Torso','Bone_003',['Bone_003','Bone_002']),('Head','Chest','Bone_017',['Bone_018','Bone_017','Bone_016']),('ArmPos','Chest','Bone_023',['Bone_023','Bone_022']),('ElbowPos','ArmPos','Bone_021',['Bone_021']),('HandPos','ElbowPos','Bone_020',['Bone_020','Bone_019']),('ArmNeg','Chest','Bone_028',['Bone_028','Bone_027']),('ElbowNeg','ArmNeg','Bone_026',['Bone_026']),('HandNeg','ElbowNeg','Bone_025',['Bone_025','Bone_024']),('HipPos','Pelvis','Bone_010',['Bone_010']),('KneePos','HipPos','Bone_009',['Bone_009']),('FootPos','KneePos','Bone_008',['Bone_008','Bone_007','Bone_006']),('HipNeg','Pelvis','Bone_015',['Bone_015']),('KneeNeg','HipNeg','Bone_014',['Bone_014']),('FootNeg','KneeNeg','Bone_013',['Bone_013','Bone_012','Bone_011'])]
# Pos/Neg refer to screen-space for the +Z front view (not anatomical sides).
# All source joint weights are mapped exactly once.
oldnames=[doc['nodes'][n]['name'] for n in doc['skins'][0]['joints']];mapping={b:i for i,(_,_,_,bs) in enumerate(spec) for b in bs};assert set(mapping)==set(oldnames)
attrs=doc['meshes'][0]['primitives'][0]['attributes'];ids=np.array(g.accessor(doc,raw,attrs['JOINTS_0']));w=np.array(g.accessor(doc,raw,attrs['WEIGHTS_0']),dtype=np.float32);ni=np.zeros_like(ids,dtype=np.uint8);nw=np.zeros_like(w,dtype=np.float32)
for v in range(len(ids)):
 merged={}
 for j,weight in zip(ids[v],w[v]):
  if weight>0:
   k=mapping[oldnames[j]];merged[k]=merged.get(k,0.0)+float(weight)
 for slot,(j,weight) in enumerate(sorted(merged.items(),key=lambda x:-x[1])):ni[v,slot]=j;nw[v,slot]=weight
assert np.max(np.abs(nw.sum(axis=1)-1))<1e-5
binary=bytearray(raw)
def view(data,target=None):
 while len(binary)%4:binary.append(0)
 offset=len(binary);binary.extend(data);d={'buffer':0,'byteOffset':offset,'byteLength':len(data)}
 if target is not None:d['target']=target
 doc['bufferViews'].append(d);return len(doc['bufferViews'])-1
def accessor(data,component,count,typ,target=None):
 doc['accessors'].append({'bufferView':view(data,target),'componentType':component,'count':count,'type':typ});return len(doc['accessors'])-1
attrs['JOINTS_0']=accessor(ni.tobytes(),5121,len(ni),'VEC4',34962);attrs['WEIGHTS_0']=accessor(nw.astype('<f4').tobytes(),5126,len(nw),'VEC4',34962)
positions={name:loc[src] for name,_,src,_ in spec};indices={}
for name,parent,src,_ in spec:
 point=positions[name];local=point-(positions[parent] if parent else np.zeros(3));indices[name]=len(doc['nodes']);doc['nodes'].append({'name':'Trial_'+name,'translation':local.tolist()})
for name,parent,_,_ in spec:
 if parent:doc['nodes'][indices[parent]].setdefault('children',[]).append(indices[name])
root_index=doc['scenes'][doc.get('scene',0)]['nodes'][0];doc['nodes'][root_index]['children']=[29,indices['Root']]
binds=[]
for name,_,_,_ in spec:
 mat=np.eye(4,dtype=np.float32);mat[:3,3]=-positions[name];binds.extend(mat.flatten(order='F'))
a=accessor(np.asarray(binds,dtype='<f4').tobytes(),5126,len(spec),'MAT4');doc['skins']=[{'name':'ExperimentalReplacement_NOT_APPROVED','joints':[indices[x[0]] for x in spec],'skeleton':indices['Root'],'inverseBindMatrices':a}];doc['buffers'][0]['byteLength']=len(binary)
out.parent.mkdir(parents=True,exist_ok=True);out.write_bytes(g.serialize(doc,bytes(binary)));print('EXPERIMENTAL candidate',out,'sha256',g.sha(out.read_bytes()),'joints',len(spec),'verts',len(w))
