#!/usr/bin/env python3
"""Create a reversible, UNAPPROVED core-motion GLB from the unchanged source.

Based on spatial/weight/probe candidates in milestone_01_1_rig_probe.json.
This is a review prototype, not a polished production animation library.
"""
import argparse
import json
import math
import struct
from pathlib import Path
import toast_pipeline as base
import rig_probe
import numpy as np

# Each tuple is (joint, world-rest X rotation, independent beat angles in degrees).
# Timing is expressed as normalized clip phase; no root channels are emitted.
PROFILES = {
    'walk': (1.2, True, [
        ('Bone_010', [-12,-7,5,12,7,-5,-12]), ('Bone_015',[12,7,-5,-12,-7,5,12]),
        ('Bone_009',[0,6,13,3,0,0,0]), ('Bone_014',[3,0,0,0,6,13,3]),
        ('Bone_008',[3,-2,-6,1,4,0,3]), ('Bone_013',[1,4,0,3,-2,-6,1]),
        ('Bone_023',[3,2,-2,-3,-2,2,3]), ('Bone_028',[-3,-2,2,3,2,-2,-3]),
        ('Bone_021',[0,1,2,1,0,-1,0]), ('Bone_026',[1,0,-1,0,1,2,1])]),
    'run': (0.8, True, [
        ('Bone_010',[-20,-8,10,20,8,-10,-20]), ('Bone_015',[20,8,-10,-20,-8,10,20]),
        ('Bone_009',[0,10,19,5,0,0,0]), ('Bone_014',[5,0,0,0,10,19,5]),
        ('Bone_008',[4,-3,-8,2,5,1,4]), ('Bone_013',[2,5,1,4,-3,-8,2]),
        ('Bone_023',[5,3,-3,-5,-3,3,5]), ('Bone_028',[-5,-3,3,5,3,-3,-5]),
        ('Bone_021',[2,4,5,3,2,1,2]), ('Bone_026',[3,2,1,2,4,5,3]),
        ('Bone_005',[2,2,2,2,2,2,2])]),
    'jump_start': (0.5, False, [
        ('Bone_010',[0,3,7,5,-5,-8,0]), ('Bone_015',[0,3,7,5,-5,-8,0]),
        ('Bone_009',[0,-4,-9,-6,4,6,0]), ('Bone_014',[0,-4,-9,-6,4,6,0]),
        ('Bone_023',[0,-1,-2,0,4,5,2]), ('Bone_028',[0,-1,-2,0,4,5,2])]),
    'jump_loop': (0.8, True, [
        ('Bone_010',[5,6,5,4,5,6,5]), ('Bone_015',[-5,-4,-5,-6,-5,-4,-5]),
        ('Bone_009',[-6,-5,-6,-7,-6,-5,-6]), ('Bone_014',[-4,-3,-4,-5,-4,-3,-4]),
        ('Bone_023',[4,5,4,3,4,5,4]), ('Bone_028',[3,4,3,2,3,4,3])]),
    'landing': (0.6, False, [
        ('Bone_010',[-4,3,8,6,3,1,0]), ('Bone_015',[-4,3,8,6,3,1,0]),
        ('Bone_009',[3,-4,-10,-8,-4,-1,0]), ('Bone_014',[3,-4,-10,-8,-4,-1,0]),
        ('Bone_023',[4,1,-3,-2,1,1,0]), ('Bone_028',[4,1,-3,-2,1,1,0])]),
    'basic_attack': (0.7, False, [
        ('Bone_023',[0,-3,-6,10,7,2,0]), ('Bone_021',[0,4,8,-8,-4,2,0]),
        ('Bone_028',[0,1,2,3,2,1,0]), ('Bone_010',[0,1,2,1,0,0,0])]),
}


def smooth(values, phase):
    n = len(values)-1
    position = min(max(phase,0.0),1.0)*n
    index = min(int(position),n-1)
    u = position-index
    u = u*u*(3-2*u)
    return values[index]*(1-u)+values[index+1]*u


def main():
    parser=argparse.ArgumentParser(); parser.add_argument('--source',type=Path,required=True); parser.add_argument('--mapping',type=Path,required=True); parser.add_argument('--output',type=Path,required=True)
    args=parser.parse_args(); source=args.source.resolve(strict=True); out=args.output.resolve()
    repo = Path(__file__).resolve().parents[2]
    protected = [source, repo/'google_drive/super Toast character.glb', repo/'godot/assets/toast_original.glb', repo/'godot/assets/toast_idle_prototype.glb']
    if any(out == p.resolve() or (out.exists() and p.exists() and out.samefile(p)) for p in protected):
        raise ValueError('Cannot overwrite original or approved idle')
    data=source.read_bytes()
    if base.sha(data)!=base.EXPECTED_SHA: raise ValueError('Original hash mismatch')
    doc, binary=base.read_glb(data); mapping=json.loads(args.mapping.read_text(encoding='utf-8'))
    if mapping['source_sha256']!=base.EXPECTED_SHA: raise ValueError('Probe report mismatch')
    joint_info={x['name']:x for x in mapping['joints']}; node_index={n.get('name'):i for i,n in enumerate(doc['nodes'])}; original=json.loads(json.dumps(doc)); output=bytearray(binary)
    animations=[]
    def add_view(raw):
        while len(output)%4: output.append(0)
        offset=len(output); output.extend(raw); i=len(doc['bufferViews']); doc['bufferViews'].append({'buffer':0,'byteOffset':offset,'byteLength':len(raw)}); return i
    def add_accessor(view, count, typ, **extra):
        i=len(doc['accessors']); a={'bufferView':view,'componentType':5126,'count':count,'type':typ}; a.update(extra);doc['accessors'].append(a);return i
    for name,(duration,loop,tracks) in PROFILES.items():
        frames=round(duration*30); times=[i/30 for i in range(frames+1)]; times[-1]=duration
        tv=add_view(struct.pack('<'+'f'*len(times),*times)); ti=add_accessor(tv,len(times),'SCALAR',min=[0.0],max=[duration]); channels=[];samplers=[]
        for joint,values in tracks:
            if joint not in node_index or joint=='Bone_000': raise ValueError('Unexpected target: '+joint)
            node=doc['nodes'][node_index[joint]]
            if 'matrix' in node: raise ValueError('Matrix target unsupported')
            rest=node.get('rotation',[0,0,0,1]); norm=math.sqrt(sum(v*v for v in rest));rest=tuple(v/norm for v in rest)
            axes=joint_info[joint]['local_xyz_axes_world_unit']; local_axis=[axes[i][0] for i in range(3)]; axisnorm=math.sqrt(sum(x*x for x in local_axis));local_axis=[x/axisnorm for x in local_axis]
            qvalues=[]
            for i in range(frames+1):
                theta=math.radians(smooth(values,i/frames)); s=math.sin(theta/2)
                q=base.mul(rest,(*[x*s for x in local_axis],math.cos(theta/2)));qvalues.append(q)
            if loop:qvalues[-1]=qvalues[0]
            rv=add_view(b''.join(struct.pack('<4f',*q) for q in qvalues));ri=add_accessor(rv,len(qvalues),'VEC4')
            samplers.append({'input':ti,'output':ri,'interpolation':'LINEAR'});channels.append({'sampler':len(samplers)-1,'target':{'node':node_index[joint],'path':'rotation'}})
        animations.append({'name':name,'samplers':samplers,'channels':channels})
    # Grounded clips get a measured vertical-only skeleton-root correction.
    # The CharacterBody3D world transform remains gameplay-controlled. This
    # prevents sampled foot penetration, but does NOT guarantee planted feet.
    nodes=doc['nodes']; parents={c:i for i,n in enumerate(nodes) for c in n.get('children',[])}
    skin=doc['skins'][0]; attrs=doc['meshes'][0]['primitives'][0]['attributes']
    positions=np.asarray(base.accessor(doc,binary,attrs['POSITION']),dtype=np.float64)
    ground=positions[:,1] < 0.25
    p4=np.column_stack((positions[ground],np.ones(int(ground.sum()))))
    jids=np.asarray(base.accessor(doc,binary,attrs['JOINTS_0']))[ground]
    weights=np.asarray(base.accessor(doc,binary,attrs['WEIGHTS_0']))[ground]
    binds=[np.array(x).reshape((4,4),order='F') for x in base.accessor(doc,binary,skin['inverseBindMatrices'])]
    jw=[np.sum(np.where(jids==i,weights,0),axis=1) for i in range(len(skin['joints']))]
    ground_y=float(positions[:,1].min())
    root_index=node_index['Bone_000']; root_rest=nodes[root_index].get('translation',[0,0,0])
    for animation in animations:
        if animation['name'] not in ('walk','run','jump_start','landing','basic_attack'): continue
        tracks={c['target']['node']:base.accessor(doc,bytes(output),animation['samplers'][c['sampler']]['output']) for c in animation['channels']}
        frame_count=len(next(iter(tracks.values()))); corrections=[]
        for frame in range(frame_count):
            cache={}
            def world(i):
                if i not in cache:
                    node=dict(nodes[i])
                    if i in tracks: node['rotation']=tracks[i][frame]
                    local=rig_probe.transform(node)
                    cache[i]=world(parents[i])@local if i in parents else local
                return cache[i]
            skinned=np.zeros((len(p4),4))
            for i,j in enumerate(skin['joints']):
                skinned+=jw[i][:,None]*((world(j)@binds[i]@p4.T).T)
            corrections.append(max(0.0,ground_y-float(skinned[:,1].min()))+0.0001)
        if animation['name'] in ('walk','run'): corrections[-1]=corrections[0]
        tv=add_view(b''.join(struct.pack('<3f',root_rest[0],root_rest[1]+v,root_rest[2]) for v in corrections))
        accessor=add_accessor(tv,frame_count,'VEC3'); time_accessor=animation['samplers'][0]['input']
        animation['samplers'].append({'input':time_accessor,'output':accessor,'interpolation':'LINEAR'})
        animation['channels'].append({'sampler':len(animation['samplers'])-1,'target':{'node':root_index,'path':'translation'}})
    doc['animations']=animations;doc['buffers'][0]['byteLength']=len(output)
    assert output[:len(binary)]==binary
    for k in ('nodes','skins','meshes','materials','images','textures'): assert doc.get(k)==original.get(k)
    asset=base.serialize(doc,bytes(output));out.parent.mkdir(parents=True,exist_ok=True);out.write_bytes(asset)
    if base.sha(source.read_bytes())!=base.EXPECTED_SHA: raise RuntimeError('Source changed')
    print('Generated experimental asset:',out,'sha256',base.sha(asset)); print('Clips:',', '.join(PROFILES))

if __name__=='__main__': main()
