import sys,argparse,numpy as np
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'tools/gltf'));import toast_pipeline as g,rig_probe
parser=argparse.ArgumentParser();parser.add_argument('--candidate',type=Path,default=ROOT/'godot/assets/toast_skin_repair_diagnostic_unapproved.glb');args=parser.parse_args()
D,B=g.read_glb(open(ROOT/'godot/assets/toast_original.glb','rb').read());R,C=g.read_glb(args.candidate.read_bytes());I,IB=g.read_glb(open(ROOT/'godot/assets/toast_idle_prototype.glb','rb').read());nodes=D['nodes'];skin=D['skins'][0];a=D['meshes'][0]['primitives'][0]['attributes'];p=np.array(g.accessor(D,B,a['POSITION']));p4=np.c_[p,np.ones(len(p))];ids=np.array(g.accessor(D,B,a['JOINTS_0']));ids2=np.array(g.accessor(R,C,a['JOINTS_0']));w=np.array(g.accessor(D,B,a['WEIGHTS_0']));w2=np.array(g.accessor(R,C,a['WEIGHTS_0']));bind=[np.array(x).reshape(4,4,order='F') for x in g.accessor(D,B,skin['inverseBindMatrices'])];par={c:i for i,n in enumerate(nodes) for c in n.get('children',[])};clip=I['animations'][0];ch=clip['channels'][0];vals=g.accessor(I,IB,clip['samplers'][ch['sampler']]['output']);bone=ch['target']['node'];print('Idle',clip['name'],'bone',nodes[bone]['name'],'frames',len(vals));maxdelta=0
for frame in range(len(vals)):
 cache={}
 def world(i):
  if i not in cache:
   nd=dict(nodes[i]);
   if i==bone:nd['rotation']=vals[frame]
   mat=rig_probe.transform(nd);cache[i]=world(par[i])@mat if i in par else mat
  return cache[i]
 output=[]
 for idx,weights in [(ids,w),(ids2,w2)]:
  out=np.zeros((len(p4),4))
  for j,n in enumerate(skin['joints']):out+=np.sum(np.where(idx==j,weights,0),axis=1)[:,None]*((world(n)@bind[j]@p4.T).T)
  output.append(out)
 maxdelta=max(maxdelta,float(np.linalg.norm(output[0][:,:3]-output[1][:,:3],axis=1).max()))
print('sampled idle max skin delta',maxdelta)

if maxdelta >= 1e-5: raise SystemExit('FAIL: sampled Idle deformation differs')
print('PASS: sampled Idle CPU skinning agrees; not graphical validation')
