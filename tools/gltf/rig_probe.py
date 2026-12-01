#!/usr/bin/env python3
"""Read-only GLB rest-pose and small-angle skinning probe. Requires NumPy.

Matrix arrays are row-major in the report; the source glTF MAT4 accessor is
column-major. Probes predict linear blend skinning, not visual correctness.
"""
import argparse
import json
import math
from pathlib import Path

import numpy as np
import toast_pipeline as gltf


def transform(node):
    if 'matrix' in node:
        return np.array(node['matrix'], dtype=np.float64).reshape((4, 4), order='F')
    x, y, z, w = node.get('rotation', [0, 0, 0, 1])
    norm = math.sqrt(x*x + y*y + z*z + w*w)
    x, y, z, w = x/norm, y/norm, z/norm, w/norm
    r = np.array([[1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)],
                  [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)],
                  [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)]])
    m = np.eye(4); m[:3, :3] = r @ np.diag(node.get('scale', [1, 1, 1]))
    m[:3, 3] = node.get('translation', [0, 0, 0])
    return m


def rot(axis, angle):
    c, s = math.cos(angle), math.sin(angle)
    r = np.eye(4)
    if axis == 'X': r[:3, :3] = [[1,0,0],[0,c,-s],[0,s,c]]
    if axis == 'Y': r[:3, :3] = [[c,0,s],[0,1,0],[-s,0,c]]
    if axis == 'Z': r[:3, :3] = [[c,-s,0],[s,c,0],[0,0,1]]
    return r


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--source', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    source = args.source.resolve(strict=True); output = args.output.resolve()
    if source == output: raise ValueError('Cannot overwrite the source')
    data = source.read_bytes()
    if gltf.sha(data) != gltf.EXPECTED_SHA: raise ValueError('Unexpected source hash')
    doc, binary = gltf.read_glb(data); nodes = doc['nodes']; skin = doc['skins'][0]; joint_nodes = skin['joints']
    if len(joint_nodes) != 29 or len(doc['skins']) != 1 or len(doc['meshes']) != 1:
        raise ValueError('Unexpected source structure')
    parents = {child: i for i,n in enumerate(nodes) for child in n.get('children', [])}
    locals_ = [transform(n) for n in nodes]; globals_ = {}
    def global_matrix(i):
        if i not in globals_:
            globals_[i] = global_matrix(parents[i]) @ locals_[i] if i in parents else locals_[i]
        return globals_[i]
    for i in range(len(nodes)): global_matrix(i)
    mesh_node = next(i for i,n in enumerate(nodes) if n.get('mesh') == 0 and n.get('skin') == 0)
    if not np.allclose(globals_[mesh_node], np.eye(4), atol=1e-7):
        raise ValueError('Probe assumes identity skinned mesh global transform')
    primitive = doc['meshes'][0]['primitives'][0]; attrs = primitive['attributes']
    pos = np.asarray(gltf.accessor(doc, binary, attrs['POSITION']), dtype=np.float64)
    posh = np.column_stack((pos, np.ones(len(pos))))
    indices = np.asarray(gltf.accessor(doc, binary, attrs['JOINTS_0']), dtype=np.int32)
    weights = np.asarray(gltf.accessor(doc, binary, attrs['WEIGHTS_0']), dtype=np.float64)
    inverse_binds = [np.array(a).reshape((4, 4), order='F') for a in gltf.accessor(doc, binary, skin['inverseBindMatrices'])]
    # Store weighted homogeneous contributions for each joint. Zero weights do not contribute.
    contributions = []
    for j,node_index in enumerate(joint_nodes):
        w = np.sum(np.where(indices == j, weights, 0), axis=1)
        points = (globals_[node_index] @ inverse_binds[j] @ posh.T).T
        contributions.append((w, points))
    rest_pos = sum(w[:, None] * points for w,points in contributions)[:, :3]
    rest_error = np.linalg.norm(rest_pos-pos, axis=1)
    records = []
    for j,node_index in enumerate(joint_nodes):
        node = nodes[node_index]; parent = parents.get(node_index)
        descendants = []
        for k,other in enumerate(joint_nodes):
            current = other
            while current is not None and current != node_index:
                current = parents.get(current)
            if current == node_index: descendants.append(k)
        w, _ = contributions[j]; mask = w > 0.05
        weighted_center = (pos[mask] * w[mask, None]).sum(axis=0) / w[mask].sum() if mask.any() else np.zeros(3)
        probes = {}
        for axis in 'XYZ':
            world = globals_[node_index]; delta = world @ rot(axis, math.radians(5)) @ np.linalg.inv(world)
            displacement = np.zeros((len(pos), 3))
            for k in descendants:
                wk, pts = contributions[k]
                displacement += wk[:, None] * ((delta @ pts.T).T[:, :3] - pts[:, :3])
            magnitude = np.linalg.norm(displacement, axis=1); moved = magnitude > 0.001
            probes[axis] = {'angle_degrees': 5, 'vertices_displaced_over_0_001_units': int(moved.sum()),
                            'max_displacement': float(magnitude.max()),
                            'rms_displacement_all_vertices': float(np.sqrt(np.mean(magnitude*magnitude))),
                            'affected_rest_bounds_min': pos[moved].min(axis=0).tolist() if moved.any() else None,
                            'affected_rest_bounds_max': pos[moved].max(axis=0).tolist() if moved.any() else None}
        children = [child for child in node.get('children', []) if child in joint_nodes]
        records.append({'name': node.get('name'), 'node_index': node_index,
            'parent': nodes[parent].get('name') if parent is not None else None,
            'children': [nodes[k].get('name') for k in children],
            'local_rest_matrix_rows': locals_[node_index].tolist(),
            'global_rest_matrix_rows': globals_[node_index].tolist(),
            'joint_position_world': globals_[node_index][:3, 3].tolist(),
            'local_xyz_axes_world_unit': [(globals_[node_index][:3, i] / np.linalg.norm(globals_[node_index][:3, i])).tolist() for i in range(3)],
            'child_joint_distances': {nodes[k].get('name'): float(np.linalg.norm(globals_[k][:3, 3]-globals_[node_index][:3, 3])) for k in children},
            'inverse_bind_matrix_rows': inverse_binds[j].tolist(),
            'direct_weight_over_0_05_vertex_count': int(mask.sum()),
            'direct_weighted_centroid': weighted_center.tolist() if mask.any() else None,
            'direct_weight_bounds_min': pos[mask].min(axis=0).tolist() if mask.any() else None,
            'direct_weight_bounds_max': pos[mask].max(axis=0).tolist() if mask.any() else None,
            'probe_positive_5_degrees': probes})
    report = {'source_sha256': gltf.sha(data), 'coordinate_system': 'glTF right-handed Y-up; forward not determined',
              'vertex_count': len(pos), 'neutral_max_skin_reconstruction_error': float(rest_error.max()),
              'neutral_rms_skin_reconstruction_error': float(np.sqrt(np.mean(rest_error*rest_error))),
              'method': 'CPU glTF linear blend skinning; +5 degrees about each joint local X/Y/Z; descendants included; compare with numerical rest deformation; affected bounds refer to original mesh positions; units are glTF units.',
              'limitations': ['Child-joint distances are not actual bone lengths or terminal bone tails.',
                              'Probe is numerical only; no visual inspection, contact or anatomy validation.',
                              'World-space skin calculation assumes identity global mesh transform, checked by the script.'], 'joints': records}
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(report, indent=2), encoding='utf-8')
    print('Wrote', output, 'neutral max error', report['neutral_max_skin_reconstruction_error'])

if __name__ == '__main__': main()
