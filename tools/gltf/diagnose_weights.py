#!/usr/bin/env python3
"""Read-only source-rig weight and bind diagnostics; regions are geometric, not anatomy labels."""
import argparse, json
from pathlib import Path
import numpy as np
import toast_pipeline as gltf
import rig_probe


def main():
    ap=argparse.ArgumentParser();ap.add_argument('--source',type=Path,required=True);ap.add_argument('--output',type=Path,required=True);args=ap.parse_args()
    source=args.source.resolve(strict=True);out=args.output.resolve()
    protected=[source,Path('godot/assets/toast_original.glb').resolve(),Path('godot/assets/toast_idle_prototype.glb').resolve()]
    if out.suffix.lower()=='.glb' or any(out==p or (out.exists() and p.exists() and out.samefile(p)) for p in protected):raise ValueError('Protected asset output')
    raw=source.read_bytes()
    if gltf.sha(raw)!=gltf.EXPECTED_SHA:raise ValueError('Unexpected source')
    doc,data=gltf.read_glb(raw);nodes=doc['nodes'];skin=doc['skins'][0];joints=skin['joints'];parents={c:i for i,n in enumerate(nodes) for c in n.get('children',[])}
    def world(i):
        local=rig_probe.transform(nodes[i]);return world(parents[i])@local if i in parents else local
    attrs=doc['meshes'][0]['primitives'][0]['attributes'];pos=np.asarray(gltf.accessor(doc,data,attrs['POSITION']));ids=np.asarray(gltf.accessor(doc,data,attrs['JOINTS_0']));ws=np.asarray(gltf.accessor(doc,data,attrs['WEIGHTS_0']));binds=[np.array(x).reshape(4,4,order='F') for x in gltf.accessor(doc,data,skin['inverseBindMatrices'])]
    wmat=np.stack([np.sum(np.where(ids==j,ws,0),axis=1) for j in range(len(joints))],axis=1)
    rows=[]
    for j,node in enumerate(joints):
        g=world(node);basis=g[:3,:3];metric={'skin_joint_index':j,'node_index':node,'name':nodes[node]['name'],'bind_identity_max_abs_error':float(np.max(np.abs(g@binds[j]-np.eye(4)))), 'global_basis_orthonormal_max_abs_error':float(np.max(np.abs(basis.T@basis-np.eye(3)))),'global_basis_determinant':float(np.linalg.det(basis)), 'direct_weight_sum':float(wmat[:,j].sum()), 'direct_weight_max':float(wmat[:,j].max())}
        # Sphere around joint position samples mesh surface, not a segmented anatomical region.
        mask=np.linalg.norm(pos-g[:3,3],axis=1)<0.12
        count=int(mask.sum());metric['surface_vertices_within_0_12']=count
        if count:
            avg=wmat[mask].mean(axis=0);order=np.argsort(avg)[::-1][:6]
            metric['nearby_mean_weights']=[{'joint':nodes[joints[k]]['name'],'mean':float(avg[k])} for k in order if avg[k]>0.0001]
            metric['nearby_blended_fraction_over_0_05']=float(np.mean((wmat[mask]>.05).sum(axis=1)>=2))
        else:metric['nearby_mean_weights']=[];metric['nearby_blended_fraction_over_0_05']=None
        rows.append(metric)
    report={'source_sha256':gltf.sha(raw),'method':'Sphere radius 0.12 glTF units about each joint, surface vertices only, raw direct weights; not anatomical segmentation. Bind residual compares global-rest x inverse-bind to identity.','weight_sum_min':float(ws.sum(axis=1).min()),'weight_sum_max':float(ws.sum(axis=1).max()),'rows':rows}
    out.parent.mkdir(parents=True,exist_ok=True);out.write_text(json.dumps(report,indent=2)+'\n');print('Wrote',out)
if __name__=='__main__':main()
