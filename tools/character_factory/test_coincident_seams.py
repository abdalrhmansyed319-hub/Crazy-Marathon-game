"""Coincident-position separation at four isolated poses; not a surface-quality test."""
import sys
from pathlib import Path
import numpy as np
from scipy.spatial import cKDTree
R=Path(__file__).resolve().parents[2];sys.path.insert(0,str(R/'tools/gltf'));import toast_pipeline as g, rig_probe
for fname in ('toast_skin_repair_diagnostic_unapproved.glb','toast_face_weight_trial_unapproved.glb'):
 d,b=g.read_glb((R/'godot/assets'/fname).read_bytes());ns=d['nodes'];sk=d['skins'][0];a=d['meshes'][0]['primitives'][0]['attributes'];p=np.array(g.accessor(d,b,a['POSITION']));ids=np.array(g.accessor(d,b,a['JOINTS_0']));w=np.array(g.accessor(d,b,a['WEIGHTS_0']));bind=[np.array(x).reshape(4,4,order='F') for x in g.accessor(d,b,sk['inverseBindMatrices'])];parents={c:i for i,n in enumerate(ns) for c in n.get('children',[])};pairs=np.array(list(cKDTree(p).query_pairs(1e-6)),dtype=int);print(fname,'duplicate pairs',len(pairs));assert len(pairs)>0, 'No coincident pairs found'
 for name in ('Bone_023','Bone_028','Bone_010','Bone_015'):
  target=next(i for i,n in enumerate(ns) if n.get('name')==name);cache={}
  def world(i):
   if i not in cache:
    m=(world(parents[i]) if i in parents else np.eye(4))@rig_probe.transform(ns[i])
    if i==target:
     r=rig_probe.rot('X',np.deg2rad(15));t=np.eye(4);t[:3,3]=m[:3,3];m=t@r@np.linalg.inv(t)@m
    cache[i]=m
   return cache[i]
  p4=np.c_[p,np.ones(len(p))];o=np.zeros((len(p),4))
  for j,n in enumerate(sk['joints']):o+=np.where(ids==j,w,0).sum(axis=1)[:,None]*((world(n)@bind[j]@p4.T).T)
  gaps=np.linalg.norm(o[pairs[:,0],:3]-o[pairs[:,1],:3],axis=1);print(name,'max',gaps.max(),'p99',np.percentile(gaps,99),'over .001',(gaps>.001).sum(),'over .01',(gaps>.01).sum());assert np.isfinite(gaps).all() and gaps.max()<1e-5, 'Coincident points separated under probe'
