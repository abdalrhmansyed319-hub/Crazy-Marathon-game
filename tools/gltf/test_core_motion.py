#!/usr/bin/env python3
"""Data and sampled skinning tests, not animation quality certification."""
import math
import subprocess
import sys
import unittest
from pathlib import Path
import numpy as np
import toast_pipeline as base
import rig_probe

ROOT=Path(__file__).resolve().parents[2]
SOURCE=ROOT/'google_drive/super Toast character.glb'
OUTPUT=ROOT/'godot/assets/toast_core_motion_experimental.glb'
IDLE=ROOT/'godot/assets/toast_idle_prototype.glb'
EXPECTED={'walk','run','jump_start','jump_loop','landing','basic_attack'}

class MotionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source_data=SOURCE.read_bytes();cls.source,cls.srcbin=base.read_glb(cls.source_data)
        cls.doc,cls.binary=base.read_glb(OUTPUT.read_bytes())
    def test_preservation(self):
        self.assertEqual(base.sha(self.source_data),base.EXPECTED_SHA)
        self.assertEqual(base.sha(IDLE.read_bytes()),'e3b04742e7c32b9200fccd8ecd42bbe6a561de94742b1fa96bf1f3198e374bbc')
        self.assertEqual(self.binary[:len(self.srcbin)],self.srcbin)
        for key in ('nodes','skins','meshes','materials','images','textures'):
            self.assertEqual(self.doc.get(key),self.source.get(key))
        for key in ('bufferViews','accessors'):
            self.assertEqual(self.doc[key][:len(self.source[key])],self.source[key])
    def test_generator_refuses_protected_outputs(self):
        for protected in (SOURCE, ROOT/'godot/assets/toast_original.glb', IDLE):
            result=subprocess.run([sys.executable,str(ROOT/'tools/gltf/build_core_motion.py'),
                '--source',str(SOURCE),'--mapping',str(ROOT/'docs/milestone_01_1_rig_probe.json'),
                '--output',str(protected)],capture_output=True,text=True)
            self.assertNotEqual(result.returncode,0)
            self.assertIn('Cannot overwrite original or approved idle',result.stderr)
        self.assertEqual(base.sha(SOURCE.read_bytes()),base.EXPECTED_SHA)
        self.assertEqual(base.sha(IDLE.read_bytes()),'e3b04742e7c32b9200fccd8ecd42bbe6a561de94742b1fa96bf1f3198e374bbc')
    def test_tracks(self):
        self.assertEqual({a['name'] for a in self.doc['animations']}, EXPECTED)
        root=next(i for i,n in enumerate(self.doc['nodes']) if n['name']=='Bone_000')
        for anim in self.doc['animations']:
            varying=0
            for ch in anim['channels']:
                sam=anim['samplers'][ch['sampler']];times=base.accessor(self.doc,self.binary,sam['input']);values=base.accessor(self.doc,self.binary,sam['output'])
                self.assertEqual(len(times),len(values));self.assertTrue(all(a[0]<b[0] for a,b in zip(times,times[1:])))
                self.assertEqual(sam['interpolation'],'LINEAR')
                if ch['target']['node']==root:
                    self.assertEqual(ch['target']['path'],'translation')
                    self.assertTrue(all(abs(v[0]-values[0][0])<1e-7 and abs(v[2]-values[0][2])<1e-7 for v in values))
                else:
                    self.assertEqual(ch['target']['path'],'rotation')
                    self.assertTrue(all(abs(math.sqrt(sum(x*x for x in q))-1)<1e-5 for q in values))
                if any(any(abs(x-y)>1e-5 for x,y in zip(v,values[0])) for v in values[1:]):varying+=1
                if anim['name'] in ('walk','run','jump_loop'):self.assertEqual(values[0],values[-1])
            self.assertGreater(varying,0,anim['name'])
    def test_sampled_ground(self):
        doc=self.doc; data=self.binary;nodes=doc['nodes'];skin=doc['skins'][0]
        parents={c:i for i,n in enumerate(nodes) for c in n.get('children',[])}
        attrs=doc['meshes'][0]['primitives'][0]['attributes'];pos=np.asarray(base.accessor(doc,data,attrs['POSITION']))
        mask=pos[:,1]<0.25; points=np.column_stack((pos[mask],np.ones(int(mask.sum()))))
        idx=np.asarray(base.accessor(doc,data,attrs['JOINTS_0']))[mask];weights=np.asarray(base.accessor(doc,data,attrs['WEIGHTS_0']))[mask]
        binds=[np.array(x).reshape((4,4),order='F') for x in base.accessor(doc,data,skin['inverseBindMatrices'])]
        jw=[np.sum(np.where(idx==i,weights,0),axis=1) for i in range(len(skin['joints']))]
        for anim in doc['animations']:
            if anim['name']=='jump_loop':continue
            tracks={(c['target']['node'],c['target']['path']):base.accessor(doc,data,anim['samplers'][c['sampler']]['output']) for c in anim['channels']}
            frames=len(next(iter(tracks.values()))); min_y=1.0
            for frame in range(frames):
                cache={}
                def world(i):
                    if i not in cache:
                        node=dict(nodes[i])
                        for path in ('rotation','translation'):
                            if (i,path) in tracks:node[path]=tracks[(i,path)][frame]
                        m=rig_probe.transform(node);cache[i]=world(parents[i])@m if i in parents else m
                    return cache[i]
                skinned=np.zeros((len(points),4))
                for i,j in enumerate(skin['joints']):skinned+=jw[i][:,None]*((world(j)@binds[i]@points.T).T)
                min_y=min(min_y,float(skinned[:,1].min()))
            print('sampled ground minimum',anim['name'],round(min_y,6))
            self.assertGreaterEqual(min_y,-0.0001,anim['name'])

if __name__=='__main__':unittest.main()
