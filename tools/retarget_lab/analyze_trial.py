import sys,json,re,numpy as np
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'tools/gltf'))
import toast_pipeline as g,rig_probe
D,B=g.read_glb(open(ROOT/'godot/assets/toast_original.glb','rb').read());nodes=D['nodes'];parents={c:i for i,n in enumerate(nodes) for c in n.get('children',[])};skin=D['skins'][0];a=D['meshes'][0]['primitives'][0]['attributes'];P=np.array(g.accessor(D,B,a['POSITION']));ids=np.array(g.accessor(D,B,a['JOINTS_0']));weights=np.array(g.accessor(D,B,a['WEIGHTS_0']));mask=P[:,1]<.25;p=P[mask];v4=np.c_[p,np.ones(len(p))];wi=ids[mask];ww=weights[mask];jw=[np.sum(np.where(wi==i,ww,0),axis=1) for i in range(len(skin['joints']))];binds=[np.array(v).reshape(4,4,order='F') for v in g.accessor(D,B,skin['inverseBindMatrices'])]; byname={n.get('name'):i for i,n in enumerate(nodes)}
results=json.load(open(sys.argv[1]))
for name,clip in results.items():
 tracks={}
 for tr in clip['tracks']:
  m=re.match(r'\.bones\[(.*?)\]\.(.*)',tr['name']);
  if not m or m[2]!='quaternion': continue # no root position to hide problems
  tracks[byname[m[1]]]=np.array(tr['values']).reshape(-1,4)
 frames=min(map(len,tracks.values()));ymin=1;maxdeform=0; maxdiff=0
 for i in range(frames):
  cache={}
  def world(n):
   if n not in cache:
    item=dict(nodes[n]);
    if n in tracks:item['rotation']=tracks[n][i]
    local=rig_probe.transform(item);cache[n]=world(parents[n])@local if n in parents else local
   return cache[n]
  out=np.zeros((len(p),4))
  for j,n in enumerate(skin['joints']):out+=jw[j][:,None]*((world(n)@binds[j]@v4.T).T)
  ymin=min(ymin,out[:,1].min());maxdeform=max(maxdeform,float(np.linalg.norm(out[:,:3]-p,axis=1).max()))
 for arr in tracks.values():
  d=abs(np.dot(arr[0],arr[-1]));maxdiff=max(maxdiff,2*np.arccos(min(1,d)))
 print(name,'frames',frames,'footregion_min_y',round(ymin,4),'max foot-region displacement',round(maxdeform,4),'endpoint_rotation_degrees',round(np.degrees(maxdiff),2))
