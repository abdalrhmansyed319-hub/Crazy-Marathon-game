#!/usr/bin/env python3
"""Build an UNAPPROVED jump animation candidate from the exact untouched Toastie GLB.

Run from repository root. Requires numpy. Mesh, skeleton, material and source clips
are never changed in place; the output is a separate duplicate review asset.
"""
import sys,math,struct,copy
from pathlib import Path
import numpy as np
sys.path.insert(0,'tools/gltf');import toast_pipeline as g,rig_probe as r
p='godot/assets/new_toast/toastie_source.glb';raw=Path(p).read_bytes(); d,b=g.read_glb(raw); assert g.sha(raw)=='c8c9552bd6ed083d484f599bc3594ca19d7f6741258dc42db4bceebd5b2a04ad'
nodes=d['nodes'];parents={c:i for i,n in enumerate(nodes) for c in n.get('children',[])};idle=next(a for a in d['animations'] if a['name']=='Idle');base={}
for c in idle['channels']:
 s=idle['samplers'][c['sampler']];base[(c['target']['node'],c['target']['path'])]=np.asarray(g.accessor(d,b,s['output'])[0]);
for (i,k) in base:
 base[(i,k)] = np.asarray(nodes[i].get(k, {"translation":[0,0,0],"rotation":[0,0,0,1],"scale":[1,1,1]}[k]), dtype=float)
def world(i):
 n=dict(nodes[i]);n.update({k:base[(i,k)] for k in ['translation','rotation','scale'] if (i,k) in base});return world(parents[i])@r.transform(n) if i in parents else r.transform(n)
byname={n.get('name'):i for i,n in enumerate(nodes)}
# Desired delta rotations expressed about the original animated joint's world axes.
# hip, knee, ankle, arm-back, arm-side, forearm, spine, head, hips-lower
profiles={
'Jump_Start':(.36,[(0,[0,0,0,0,0,0,0,0,0]),(.11,[-23,46,-23,-22,0,5,6,-4,-.033]),(.22,[4,-8,4,10,5,0,-3,3,.0]),(.36,[-22,40,-18,25,25,8,1,-1,0])]),
'Jump_Loop':(.8,[(0,[-22,40,-18,25,25,8,1,-1,0]),(.4,[-25,46,-21,30,30,12,3,-3,0]),(.8,[-22,40,-18,25,25,8,1,-1,0])]),
'Jump_Land':(.48,[(0,[-8,16,-8,20,18,5,0,0,0]),(.12,[-23,46,-23,-18,0,5,6,-4,-.04]),(.30,[-12,24,-12,-5,0,-3,4,-2,-.015]),(.48,[0,0,0,0,0,0,0,0,0])])}
keys={'mixamorig:LeftUpLeg':[(0,'X',1)],'mixamorig:RightUpLeg':[(0,'X',1)],'mixamorig:LeftLeg':[(1,'X',1)],'mixamorig:RightLeg':[(1,'X',1)],'mixamorig:LeftFoot':[(2,'X',1)],'mixamorig:RightFoot':[(2,'X',1)],'mixamorig:LeftArm':[(3,'X',1),(4,'Z',1)],'mixamorig:RightArm':[(3,'X',1),(4,'Z',-1)],'mixamorig:LeftForeArm':[(5,'X',1)],'mixamorig:RightForeArm':[(5,'X',1)],'mixamorig:Spine':[(6,'X',1)],'mixamorig:Head':[(7,'X',1)]}
bin=bytearray(b)
def add(values,typ):
 while len(bin)%4:bin.append(0)
 off=len(bin); arr=np.asarray(values,dtype='<f4');bin.extend(arr.tobytes()); vi=len(d['bufferViews']);d['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':arr.nbytes}); ai=len(d['accessors']);a={'bufferView':vi,'componentType':5126,'count':len(values),'type':typ};
 if typ=='SCALAR': a.update(min=[float(arr.min())],max=[float(arr.max())])
 d['accessors'].append(a);return ai
def smooth(times,vals,t):
 for j in range(len(times)-1):
  if t<=times[j+1]+1e-8:
   f=np.clip((t-times[j])/(times[j+1]-times[j]),0,1); f=f*f*(3-2*f);return np.array(vals[j])*(1-f)+np.array(vals[j+1])*f
 return np.array(vals[-1])
animations=[]
for clip,(duration,keyframes) in profiles.items():
 times=np.linspace(0,duration,round(duration*60)+1); tv=add(times,'SCALAR');sample=[smooth([k[0] for k in keyframes],[k[1] for k in keyframes],t) for t in times];samplers=[];channels=[]
 for (ni,path),value in base.items():
  name=nodes[ni].get('name'); series=[]
  for a in sample:
   out=value.copy()
   if path=='rotation' and name in keys:
    M=world(ni)[:3,:3];M=M/np.linalg.norm(M,axis=0);q=out.copy()
    for idx,axis,sign in keys[name]:
     globalaxis=np.eye(3)['XYZ'.index(axis)];local=M.T@globalaxis;angle=math.radians(a[idx]*sign);h=math.sin(angle/2);q=np.asarray(g.mul(q,(*list(local*h),math.cos(angle/2))));
    out=q/np.linalg.norm(q)
   elif path=='translation' and name=='mixamorig:Hips':out[1]+=a[8]
   series.append(out)
  idx=add(series,{'rotation':'VEC4','translation':'VEC3','scale':'VEC3'}[path]);samplers.append({'input':tv,'output':idx,'interpolation':'LINEAR'});channels.append({'sampler':len(samplers)-1,'target':{'node':ni,'path':path}})
 animations.append({'name':clip,'samplers':samplers,'channels':channels})
d['animations']=animations
d['buffers'][0]['byteLength']=len(bin)
out=Path('godot/assets/new_toast/jump_candidate/toastie_jump_candidate.glb')
protected=[Path(p), Path('godot/assets/toast_original.glb'), Path('godot/assets/toast_idle_prototype.glb'), Path('google_drive/super Toast character.glb')]
if any(out.resolve() == original.resolve() for original in protected):
 raise ValueError('Cannot overwrite a protected source or approved idle')
out.parent.mkdir(parents=True,exist_ok=True)
out.write_bytes(g.serialize(d,bytes(bin)))
assert g.sha(Path(p).read_bytes())=='c8c9552bd6ed083d484f599bc3594ca19d7f6741258dc42db4bceebd5b2a04ad'
print('generated',out)
