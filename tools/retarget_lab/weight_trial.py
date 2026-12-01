import sys,numpy as np
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'tools/gltf'))
import toast_pipeline as g
if len(sys.argv)!=2: raise SystemExit('Usage: weight_trial.py new-output.glb')
out=Path(sys.argv[1]).resolve()
if out.exists(): raise SystemExit('Refusing to overwrite any existing file')
if out.suffix.lower()!='.glb': raise SystemExit('Expected .glb output')
source=(ROOT/'godot/assets/toast_original.glb').read_bytes()
if g.sha(source)!=g.EXPECTED_SHA: raise ValueError('Unexpected source hash')
D,B=g.read_glb(source);a=D['meshes'][0]['primitives'][0]['attributes'];p=np.array(g.accessor(D,B,a['POSITION']));ids=np.array(g.accessor(D,B,a['JOINTS_0']));w=np.array(g.accessor(D,B,a['WEIGHTS_0']),dtype=np.float32);tri=np.array(g.accessor(D,B,D['meshes'][0]['primitives'][0]['indices'])).reshape(-1,3);joint=D['skins'][0]['joints'];names=[D['nodes'][x]['name'] for x in joint];parents=np.arange(len(p));sz=np.ones(len(p),int)
def find(x):
 while parents[x]!=x:parents[x]=parents[parents[x]];x=parents[x]
 return x
for t in tri:
 r=find(t[0])
 for b in t[1:]:
  b=find(b)
  if r!=b:
   if sz[r]<sz[b]:r,b=b,r
   parents[b]=r;sz[r]+=sz[b]
roots=np.array([find(i) for i in range(len(p))]);candidate=np.zeros(len(p),dtype=int)
for r in set(roots):
 m=roots==r;pp=p[m];lo=pp.min(0);hi=pp.max(0)
 if lo[0]>.40 and lo[1]>.40 and hi[1]<1.0 and lo[2]>-.13 and hi[2]<.13: candidate[m]=1
 if hi[0]<-.40 and lo[1]>.40 and hi[1]<1.0 and lo[2]>-.13 and hi[2]<.13: candidate[m]=-1
# Position-equivalent seam duplicates must be considered together. Only grow
# from already selected arm components; conflicting sides remain unselected.
from collections import defaultdict
by_position=defaultdict(list)
for i, point in enumerate(p): by_position[tuple(np.round(point,6))].append(i)
for group in by_position.values():
    sides=set(candidate[group])-{0}
    if len(sides)==1: candidate[group]=next(iter(sides))
changed=[];skipped=0
for side,leg,arm in [(1,'Bone_010',['Bone_028','Bone_027','Bone_026','Bone_025','Bone_024']),(-1,'Bone_015',['Bone_023','Bone_022','Bone_021','Bone_020','Bone_019'])]:
 i=names.index(leg);armids=[names.index(v) for v in arm];
 for v in np.where(candidate==side)[0]:
  bad=ids[v]==i;good=np.isin(ids[v],armids);wrong=w[v,bad].sum();base=w[v,good].sum()
  if wrong>0 and base>1e-5:
   w[v,good]*=(base+wrong)/base;w[v,bad]=0;ids[v,bad]=0;changed.append(v)
  elif wrong>0:skipped+=1
print('candidate vertices',int((candidate==1).sum()),int((candidate==-1).sum()),'changed',len(changed),'unfixable without assignment',skipped,'sums min/max',w.sum(1).min(),w.sum(1).max())
raw=bytearray(B);acc=D['accessors'][a['WEIGHTS_0']];view=D['bufferViews'][acc['bufferView']];off=view.get('byteOffset',0)+acc.get('byteOffset',0);raw[off:off+w.nbytes]=w.astype('<f4').tobytes();joint_acc=D['accessors'][a['JOINTS_0']];joint_view=D['bufferViews'][joint_acc['bufferView']];joint_off=joint_view.get('byteOffset',0)+joint_acc.get('byteOffset',0);joint_bytes=ids.astype('u1').tobytes();raw[joint_off:joint_off+len(joint_bytes)]=joint_bytes;out.write_bytes(g.serialize(D,bytes(raw)))
