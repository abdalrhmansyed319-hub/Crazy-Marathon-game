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
import numpy as np
from foot_contact_solver import FootSolver, gait_target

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
        ('Bone_010',[0,7,-8,-5,-3,-1,0]), ('Bone_015',[0,7,-8,-5,-3,-1,0]),
        ('Bone_009',[0,-9,6,4,2,1,0]), ('Bone_014',[0,-9,6,4,2,1,0]),
        ('Bone_023',[0,-2,5,4,3,2,0]), ('Bone_028',[0,-2,5,4,3,2,0])]),
    'jump_loop': (0.8, True, [
        ('Bone_010',[5,6,5,4,5,6,5]), ('Bone_015',[-5,-4,-5,-6,-5,-4,-5]),
        ('Bone_009',[-6,-5,-6,-7,-6,-5,-6]), ('Bone_014',[-4,-3,-4,-5,-4,-3,-4]),
        ('Bone_023',[4,5,4,3,4,5,4]), ('Bone_028',[3,4,3,2,3,4,3])]),
    'landing': (0.6, False, [
        ('Bone_010',[-4,3,8,6,3,1,0]), ('Bone_015',[-4,3,8,6,3,1,0]),
        ('Bone_009',[3,-4,-10,-8,-4,-1,0]), ('Bone_014',[3,-4,-10,-8,-4,-1,0]),
        ('Bone_023',[4,1,-3,-2,1,1,0]), ('Bone_028',[4,1,-3,-2,1,1,0])]),
    'basic_attack': (0.7, False, [
        ('Bone_023',[0,-4,-8,14,10,3,0]), ('Bone_021',[0,4,9,-10,-5,2,0]),
        ('Bone_028',[0,1,3,4,2,1,0])]),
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
    solvers = [FootSolver(doc,binary,mapping,side) for side in (1,-1)]
    def add_view(raw):
        while len(output)%4: output.append(0)
        offset=len(output); output.extend(raw); i=len(doc['bufferViews']); doc['bufferViews'].append({'buffer':0,'byteOffset':offset,'byteLength':len(raw)}); return i
    def add_accessor(view, count, typ, **extra):
        i=len(doc['accessors']); a={'bufferView':view,'componentType':5126,'count':count,'type':typ}; a.update(extra);doc['accessors'].append(a);return i
    for name,(duration,loop,tracks) in PROFILES.items():
        frames=round(duration*30); times=[i/30 for i in range(frames+1)]; times[-1]=duration
        tv=add_view(struct.pack('<'+'f'*len(times),*times)); ti=add_accessor(tv,len(times),'SCALAR',min=[0.0],max=[duration]); channels=[];samplers=[]
        gait_values = {}
        if name in ('walk', 'run'):
            # Fit sole movement with rotations alone; no root lift or runtime IK.
            stride, lift = (0.10, 0.012) if name == 'walk' else (0.12, 0.016)
            for side, solver in enumerate(solvers):
                samples = []
                for i in range(frames):
                    target = gait_target(i / frames + side * 0.5, stride, lift)
                    samples.append(solver.solve(*target, np.zeros(4)))
                samples.append(samples[0])
                for k, index in enumerate(solver.chain):
                    gait_values[doc['nodes'][index]['name']] = [a[k] for a in samples]
            tracks = [(joint, values) for joint, values in tracks if joint not in gait_values]
            tracks += [(joint, values) for joint, values in gait_values.items()]
        for joint,values in tracks:
            if joint not in node_index or joint=='Bone_000': raise ValueError('Unexpected target: '+joint)
            node=doc['nodes'][node_index[joint]]
            if 'matrix' in node: raise ValueError('Matrix target unsupported')
            rest=node.get('rotation',[0,0,0,1]); norm=math.sqrt(sum(v*v for v in rest));rest=tuple(v/norm for v in rest)
            axes=joint_info[joint]['local_xyz_axes_world_unit']; local_axis=[axes[i][0] for i in range(3)]; axisnorm=math.sqrt(sum(x*x for x in local_axis));local_axis=[x/axisnorm for x in local_axis]
            qvalues=[]
            for i in range(frames+1):
                theta=math.radians(values[i] if joint in gait_values else smooth(values,i/frames)); s=math.sin(theta/2)
                q=base.mul(rest,(*[x*s for x in local_axis],math.cos(theta/2)));qvalues.append(q)
            if loop:qvalues[-1]=qvalues[0]
            rv=add_view(b''.join(struct.pack('<4f',*q) for q in qvalues));ri=add_accessor(rv,len(qvalues),'VEC4')
            samplers.append({'input':ti,'output':ri,'interpolation':'LINEAR'});channels.append({'sampler':len(samplers)-1,'target':{'node':node_index[joint],'path':'rotation'}})
        animations.append({'name':name,'samplers':samplers,'channels':channels})
    doc['animations']=animations;doc['buffers'][0]['byteLength']=len(output)
    assert output[:len(binary)]==binary
    for k in ('nodes','skins','meshes','materials','images','textures'): assert doc.get(k)==original.get(k)
    asset=base.serialize(doc,bytes(output));out.parent.mkdir(parents=True,exist_ok=True);out.write_bytes(asset)
    if base.sha(source.read_bytes())!=base.EXPECTED_SHA: raise RuntimeError('Source changed')
    print('Generated experimental asset:',out,'sha256',base.sha(asset)); print('Clips:',', '.join(PROFILES))

if __name__=='__main__': main()
