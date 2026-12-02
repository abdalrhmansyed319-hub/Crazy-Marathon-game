#!/usr/bin/env python3
"""Approximate CPU review still, NOT a Godot screenshot or PBR render.

Requires numpy and Pillow. Samples one base-color texel per triangle and uses
painter sorting; normal maps, transparency, filtering and exact occlusion are
not simulated. Intended for coarse deformation/forward-direction review only.
"""
import argparse
import math
import json
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
import toast_pipeline as gltf
import rig_probe


def main():
    ap=argparse.ArgumentParser();ap.add_argument('--asset',type=Path,required=True);ap.add_argument('--texture',type=Path,required=True);ap.add_argument('--output',type=Path,required=True);ap.add_argument('--animation',default='');ap.add_argument('--phase',type=float,default=0);ap.add_argument('--view',choices=['front','back','side'],default='front');ap.add_argument('--joint',default='');ap.add_argument('--axis',choices=['X','Y','Z'],default='X');ap.add_argument('--angle',type=float,default=0);ap.add_argument('--pose-file',type=Path,help='Diagnostic JSON: joint, world_axis, angle; no animation is created');args=ap.parse_args()
    data=args.asset.read_bytes();doc,binary=gltf.read_glb(data); nodes=doc['nodes'];parents={c:i for i,n in enumerate(nodes) for c in n.get('children',[])}
    attrs=doc['meshes'][0]['primitives'][0]['attributes'];pos=np.asarray(gltf.accessor(doc,binary,attrs['POSITION']));uv=np.asarray(gltf.accessor(doc,binary,attrs['TEXCOORD_0']))
    ids=np.asarray(gltf.accessor(doc,binary,attrs['JOINTS_0']));weights=np.asarray(gltf.accessor(doc,binary,attrs['WEIGHTS_0']));tri=np.asarray(gltf.accessor(doc,binary,doc['meshes'][0]['primitives'][0]['indices'])).reshape(-1,3)
    bind=[np.array(x).reshape((4,4),order='F') for x in gltf.accessor(doc,binary,doc['skins'][0]['inverseBindMatrices'])];joints=doc['skins'][0]['joints'];pt=np.c_[pos,np.ones(len(pos))]
    pose={}
    if args.animation:
        anim=next(a for a in doc.get('animations',[]) if a['name']==args.animation)
        for ch in anim['channels']:
            sampler=anim['samplers'][ch['sampler']];values=gltf.accessor(doc,binary,sampler['output']);frame=round(np.clip(args.phase,0,1)*(len(values)-1));pose[(ch['target']['node'],ch['target']['path'])]=values[frame]
    if args.joint:
        if args.animation: raise ValueError('Use either an existing animation or a single joint probe, not both')
        ni=next(i for i,n in enumerate(nodes) if n.get('name')==args.joint)
        rest=nodes[ni].get('rotation',[0,0,0,1]); norm=math.sqrt(sum(x*x for x in rest)); rest=[x/norm for x in rest]
        h=math.radians(args.angle)/2; axis={'X':(1,0,0),'Y':(0,1,0),'Z':(0,0,1)}[args.axis]
        pose[(ni,'rotation')]=gltf.mul(rest,(*[x*math.sin(h) for x in axis],math.cos(h)))
    if args.pose_file:
        if args.joint or args.animation: raise ValueError('Pose file cannot be combined with animation or joint')
        def rest_world(i):
            local=rig_probe.transform(nodes[i]);return rest_world(parents[i])@local if i in parents else local
        for sample in json.loads(args.pose_file.read_text()):
            ni=next(i for i,n in enumerate(nodes) if n.get('name')==sample['joint'])
            rest=nodes[ni].get('rotation',[0,0,0,1]);rest=np.asarray(rest,dtype=float);rest/=np.linalg.norm(rest)
            axis=np.asarray({'X':(1,0,0),'Y':(0,1,0),'Z':(0,0,1)}[sample['world_axis']],dtype=float)
            # Defined in rest-world coordinates for fair single-joint comparisons.
            axis=np.linalg.inv(rest_world(ni)[:3,:3])@axis;axis/=np.linalg.norm(axis)
            h=math.radians(sample['angle'])/2
            pose[(ni,'rotation')]=gltf.mul(rest,(*list(axis*math.sin(h)),math.cos(h)))
    cache={}
    def world(i):
        if i not in cache:
            n=dict(nodes[i])
            for key in ('rotation','translation','scale'):
                if (i,key) in pose:n[key]=pose[(i,key)]
            m=rig_probe.transform(n);cache[i]=world(parents[i])@m if i in parents else m
        return cache[i]
    vertices=np.zeros((len(pos),4))
    for j,ni in enumerate(joints):
        w=np.sum(np.where(ids==j,weights,0),axis=1);vertices+=w[:,None]*((world(ni)@bind[j]@pt.T).T)
    texture=np.asarray(Image.open(args.texture).convert('RGB'));h,w,_=texture.shape;texuv=uv[tri].mean(axis=1);colors=texture[(np.mod(texuv[:,1],1)*(h-1)).astype(int),(np.mod(texuv[:,0],1)*(w-1)).astype(int)]
    if args.view=='front':screen_x=vertices[:,0];depth=vertices[:,2]
    elif args.view=='back':screen_x=-vertices[:,0];depth=-vertices[:,2]
    else:screen_x=vertices[:,2];depth=-vertices[:,0]
    xy=np.column_stack((360+screen_x*350,650-vertices[:,1]*350)).astype(int);order=np.argsort(depth[tri].mean(axis=1));image=Image.new('RGB',(720,720),(42,47,54));draw=ImageDraw.Draw(image)
    draw.line((0,650,720,650),fill=(120,125,130),width=2)
    for i in order:draw.polygon([tuple(x) for x in xy[tri[i]]],fill=tuple(int(v) for v in colors[i]))
    args.output.parent.mkdir(parents=True,exist_ok=True);image.save(args.output)
    print('CPU diagnostic (not Godot/PBR):',args.output)

if __name__=='__main__':main()
