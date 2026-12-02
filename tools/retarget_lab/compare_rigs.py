#!/usr/bin/env python3
"""Numerical mesh-space isolated-rotation comparisons, no animations produced."""
import json,sys,argparse
from pathlib import Path
import numpy as np
R=Path(__file__).resolve().parents[2];sys.path.insert(0,str(R/'tools/gltf'));import toast_pipeline as g,rig_probe
parser=argparse.ArgumentParser();parser.add_argument('output',nargs='?',type=Path);parser.add_argument('--candidate',type=Path,default=R/'godot/assets/toast_replacement_rig_diagnostic_unapproved.glb');args=parser.parse_args()
paths=[R/'godot/assets/toast_skin_repair_diagnostic_unapproved.glb',args.candidate]
cases={'shoulder_neg':('Bone_023','Trial_ArmPos','X'),'shoulder_pos':('Bone_028','Trial_ArmNeg','X'),'elbow_neg':('Bone_021','Trial_ElbowPos','X'),'elbow_pos':('Bone_026','Trial_ElbowNeg','X'),'hip_pos':('Bone_010','Trial_HipPos','X'),'hip_neg':('Bone_015','Trial_HipNeg','X'),'knee_pos':('Bone_009','Trial_KneePos','X'),'knee_neg':('Bone_014','Trial_KneeNeg','X'),'torso':('Bone_005','Trial_Torso','Y')}
out={}
for path in paths:
 doc,b=g.read_glb(path.read_bytes());nodes=doc['nodes'];skin=doc['skins'][0];parent={c:i for i,n in enumerate(nodes) for c in n.get('children',[])};attrs=doc['meshes'][0]['primitives'][0]['attributes'];p=np.array(g.accessor(doc,b,attrs['POSITION']));p4=np.c_[p,np.ones(len(p))];ids=np.array(g.accessor(doc,b,attrs['JOINTS_0']));weights=np.array(g.accessor(doc,b,attrs['WEIGHTS_0']));binds=[np.array(x).reshape(4,4,order='F') for x in g.accessor(doc,b,skin['inverseBindMatrices'])]; jw=[np.sum(np.where(ids==i,weights,0),axis=1) for i in range(len(skin['joints']))]
 def deform(joint=None,axis='X'):
  cache={};target=next((i for i,n in enumerate(nodes) if n.get('name')==joint),None)
  def world(i):
   if i not in cache:
    local=rig_probe.transform(nodes[i]);pworld=world(parent[i]) if i in parent else np.eye(4);m=pworld@local
    if i==target:
     # rotate around the source world axis at the current joint origin
     rot=rig_probe.rot(axis,np.deg2rad(15));delta=np.eye(4);delta[:3,3]=m[:3,3];delta=delta@rot@np.array([[1,0,0,-m[0,3]],[0,1,0,-m[1,3]],[0,0,1,-m[2,3]],[0,0,0,1]]);m=delta@m
    cache[i]=m
   return cache[i]
  sk=np.zeros((len(p),4))
  for j,n in enumerate(skin['joints']):sk+=jw[j][:,None]*((world(n)@binds[j]@p4.T).T)
  return sk[:,:3]
 neutral=deform();rows={'neutral_max_error':float(np.linalg.norm(neutral-p,axis=1).max()),'joints':len(skin['joints'])};face=(p[:,1]>.75)&(p[:,2]>.21)&(abs(p[:,0])<.4);feet=p[:,1]<.25
 for label,(a,c,axis) in cases.items():
  posed=deform(a if len(skin['joints'])==29 else c,axis);d=np.linalg.norm(posed-neutral,axis=1);rows[label]={'vertex_mean_displacement':float(d.mean()),'face_heuristic_mean_displacement':float(d[face].mean()),'face_heuristic_p95_displacement':float(np.percentile(d[face],95)),'near_ground_min_y':float(posed[feet,1].min()),'vertices_over_001':int((d>.001).sum())}
 out[path.name]=rows
print(json.dumps(out,indent=2));
if args.output:
 dest=args.output;
 if dest.exists():raise SystemExit('Refusing to overwrite')
 dest.write_text(json.dumps(out,indent=2)+'\n')
