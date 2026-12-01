"""Safeguards for an UNAPPROVED diagnostic skin-weight candidate, not quality certification."""
import sys,unittest,collections,subprocess
from pathlib import Path
import numpy as np
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT/'tools/gltf'))
import toast_pipeline as g
import rig_probe
class WeightTrialTests(unittest.TestCase):
 @classmethod
 def setUpClass(cls):
  cls.original=(ROOT/'godot/assets/toast_original.glb').read_bytes();cls.idle=(ROOT/'godot/assets/toast_idle_prototype.glb').read_bytes();cls.doc,cls.binary=g.read_glb(cls.original);cls.repair,cls.data=g.read_glb((ROOT/'godot/assets/toast_skin_repair_diagnostic_unapproved.glb').read_bytes());a=cls.doc['meshes'][0]['primitives'][0]['attributes'];cls.a=a;cls.positions=np.array(g.accessor(cls.doc,cls.binary,a['POSITION']));cls.ids=np.array(g.accessor(cls.doc,cls.binary,a['JOINTS_0']));cls.after_ids=np.array(g.accessor(cls.repair,cls.data,a['JOINTS_0']));cls.before=np.array(g.accessor(cls.doc,cls.binary,a['WEIGHTS_0']));cls.after=np.array(g.accessor(cls.repair,cls.data,a['WEIGHTS_0']))
 def test_preservation(self):
  self.assertEqual(g.sha(self.original),g.EXPECTED_SHA);self.assertEqual(g.sha(self.idle),'e3b04742e7c32b9200fccd8ecd42bbe6a561de94742b1fa96bf1f3198e374bbc')
  self.assertEqual(self.doc,self.repair);masked=bytearray(self.data)
  for key in ('WEIGHTS_0','JOINTS_0'):
   a=self.doc['accessors'][self.a[key]];v=self.doc['bufferViews'][a['bufferView']];start=v.get('byteOffset',0)+a.get('byteOffset',0);end=start+v['byteLength'];masked[start:end]=self.binary[start:end]
  self.assertEqual(self.binary,bytes(masked));self.assertNotIn('animations',self.repair)
  changed_ids=self.ids!=self.after_ids;self.assertTrue(np.all(self.after[changed_ids]==0));self.assertTrue(np.all(self.after_ids[changed_ids]==0))
 def test_generator_refuses_protected_existing_assets(self):
  for asset in ('godot/assets/toast_original.glb','godot/assets/toast_idle_prototype.glb','godot/assets/toast_skin_repair_diagnostic_unapproved.glb'):
   result=subprocess.run([sys.executable,str(ROOT/'tools/retarget_lab/weight_trial.py'),str(ROOT/asset)],capture_output=True,text=True)
   self.assertNotEqual(result.returncode,0);self.assertIn('Refusing to overwrite',result.stderr)
 def test_weights(self):
  changed=np.max(np.abs(self.before-self.after),axis=1)>1e-6;self.assertEqual(int(changed.sum()),1761);self.assertTrue(np.all(self.after>=0));self.assertLess(float(np.max(np.abs(self.after.sum(axis=1)-1))),1e-5)
  names=[self.doc['nodes'][j]['name'] for j in self.doc['skins'][0]['joints']]
  for side,leg in [(1,'Bone_010'),(-1,'Bone_015')]:
   region=changed & (self.positions[:,0]*side>.4);bad=(self.ids==names.index(leg)) & region[:,None];self.assertGreater(int(bad.sum()),0);self.assertLess(float(np.max(self.after[bad])),1e-7)
 def test_isolated_leg_probe_reduces_cross_influence(self):
  nodes=self.doc['nodes'];skin=self.doc['skins'][0];parents={c:i for i,n in enumerate(nodes) for c in n.get('children',[])};binds=[np.array(v).reshape(4,4,order='F') for v in g.accessor(self.doc,self.binary,skin['inverseBindMatrices'])];points=np.c_[self.positions,np.ones(len(self.positions))]
  for name,side in [('Bone_010',1),('Bone_015',-1)]:
   target=next(i for i,n in enumerate(nodes) if n.get('name')==name);selected=(np.max(np.abs(self.before-self.after),axis=1)>1e-6)&(self.positions[:,0]*side>.4);cache={}
   def world(i):
    if i not in cache:
     local=rig_probe.transform(nodes[i]);local=local@rig_probe.rot('X',np.deg2rad(15)) if i==target else local;cache[i]=world(parents[i])@local if i in parents else local
    return cache[i]
   def deformation(weights,ids):
    out=np.zeros((len(points),4))
    for j,n in enumerate(skin['joints']):out+=np.sum(np.where(ids==j,weights,0),axis=1)[:,None]*((world(n)@binds[j]@points.T).T)
    return np.linalg.norm(out[:,:3]-self.positions,axis=1)[selected]
   before=deformation(self.before,self.ids);after=deformation(self.after,self.after_ids)
   self.assertGreater(float(before.mean()),.003);self.assertLess(float(after.max()),1e-5)
 def test_duplicate_seam_weights_not_worse(self):
  groups=collections.defaultdict(list)
  for i,p in enumerate(self.positions):groups[tuple(np.round(p,6))].append(i)
  changed=np.max(np.abs(self.before-self.after),axis=1)>1e-6
  def diff(i,k,weights):
   a=np.zeros(29);b=np.zeros(29)
   for j,w in zip(self.ids[i],weights[i]):a[j]+=w
   for j,w in zip(self.ids[k],weights[k]):b[j]+=w
   return float(np.abs(a-b).sum())
  for ids in groups.values():
   if len(ids)>1 and any(changed[ids]):
    for i,k in zip(ids,ids[1:]):self.assertLessEqual(diff(i,k,self.after)-diff(i,k,self.before),0.01)
if __name__=='__main__':unittest.main()
