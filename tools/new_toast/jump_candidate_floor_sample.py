import sys,json,numpy as np
sys.path.insert(0,'tools/gltf');import toast_pipeline as g,rig_probe
D,B=g.read_glb(open('godot/assets/new_toast/jump_candidate/toastie_jump_candidate.glb','rb').read());N=D['nodes'];S=D['skins'][0];A=D['meshes'][0]['primitives'][0]['attributes'];P=np.asarray(g.accessor(D,B,A['POSITION']));p4=np.c_[P,np.ones(len(P))];ids=np.asarray(g.accessor(D,B,A['JOINTS_0']));weights=np.asarray(g.accessor(D,B,A['WEIGHTS_0']));bind=[np.asarray(x).reshape(4,4,order='F') for x in g.accessor(D,B,S['inverseBindMatrices'])];par={c:i for i,n in enumerate(N) for c in n.get('children',[])};jointweights=[np.where(ids==i,weights,0).sum(axis=1) for i in range(len(bind))];foot=P[:,1]<.16
out={}
for name in ('Jump_Start','Jump_Loop','Jump_Land'):
 a=next(x for x in D['animations'] if x['name']==name);times=np.asarray(g.accessor(D,B,a['samplers'][0]['input'])).reshape(-1);channels=[(c['target']['node'],c['target']['path'],np.asarray(g.accessor(D,B,a['samplers'][c['sampler']]['output']))) for c in a['channels']];mins=[];footmins=[]
 for frame in range(len(times)):
  overrides={(i,k):v[frame] for i,k,v in channels};cache={}
  def world(i):
   if i not in cache:
    n=dict(N[i]);n.update({k:overrides[i,k] for k in ('translation','rotation','scale') if (i,k) in overrides});m=rig_probe.transform(n);cache[i]=world(par[i])@m if i in par else m
   return cache[i]
  sk=np.zeros((len(P),4))
  for k,n in enumerate(S['joints']):sk+=jointweights[k][:,None]*((world(n)@bind[k]@p4.T).T)
  mins.append(float(sk[:,1].min()));footmins.append(float(sk[foot,1].min()))
 out[name]={'frames':len(times),'min_y':min(mins),'max_of_frame_min_y':max(mins),'foot_region_min_y':min(footmins),'samples_below_minus_001':sum(v<-.01 for v in footmins)}
 print(name,out[name])
open('docs/character/new_toast/jump_candidate_floor_metrics.json','w').write(json.dumps(out,indent=2)+'\n')
