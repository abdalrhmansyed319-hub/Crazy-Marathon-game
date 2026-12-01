#!/usr/bin/env python3
"""Inspect the original GLB and generate a separate, deliberately unapproved idle.

Python 3 standard library only. This is asset-specific, not a general glTF editor.
"""
import argparse
import hashlib
import json
import math
import struct
from pathlib import Path

EXPECTED_SHA = 'aa2a23b71ff071d0e652e4a7b20476fa05df0ef193c37d9f1ea8e1ef985ae424'


def sha(data):
    return hashlib.sha256(data).hexdigest()


def read_glb(data):
    magic, version, length = struct.unpack_from('<4sII', data, 0)
    if magic != b'glTF' or version != 2 or length != len(data):
        raise ValueError('Invalid GLB 2 header or length')
    pos = 12
    chunks = []
    while pos < len(data):
        length, kind = struct.unpack_from('<I4s', data, pos)
        pos += 8
        if pos + length > len(data):
            raise ValueError('Truncated GLB chunk')
        chunks.append((kind, data[pos:pos + length]))
        pos += length
    if len(chunks) != 2 or chunks[0][0] != b'JSON' or chunks[1][0] != b'BIN\x00':
        raise ValueError('Expected exactly one JSON and one BIN chunk')
    doc = json.loads(chunks[0][1])
    if len(doc['buffers']) != 1 or 'uri' in doc['buffers'][0]:
        raise ValueError('Expected one embedded buffer')
    return doc, chunks[1][1]


def accessor(doc, binary, index):
    a = doc['accessors'][index]
    if 'sparse' in a or a.get('normalized', False):
        raise ValueError('Sparse/normalized accessor is not supported by this inspection tool')
    view = doc['bufferViews'][a['bufferView']]
    if view['buffer'] != 0:
        raise ValueError('Unexpected buffer')
    fmt = {5121: 'B', 5123: 'H', 5125: 'I', 5126: 'f'}[a['componentType']]
    count = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}[a['type']]
    unpack = struct.Struct('<' + fmt * count)
    stride = view.get('byteStride', unpack.size)
    start = view.get('byteOffset', 0) + a.get('byteOffset', 0)
    if stride < unpack.size or (a['count'] and start + (a['count'] - 1) * stride + unpack.size > view.get('byteOffset', 0) + view['byteLength']):
        raise ValueError('Accessor exceeds view bounds')
    return [unpack.unpack_from(binary, start + i * stride) for i in range(a['count'])]


def inspect(doc, binary, data):
    nodes = doc['nodes']
    parents = {}
    for index, node in enumerate(nodes):
        for child in node.get('children', []):
            if child in parents:
                raise ValueError('Node has multiple parents')
            parents[child] = index
    skin = doc['skins'][0]
    joints = skin['joints']
    binds = accessor(doc, binary, skin['inverseBindMatrices'])
    if len(binds) != len(joints):
        raise ValueError('Inverse bind count mismatch')
    bone_data = []
    for index, joint in enumerate(joints):
        node = nodes[joint]
        bone_data.append({'joint_index': index, 'node_index': joint, 'name': node.get('name'),
            'parent_node_index': parents.get(joint),
            'parent_name': nodes[parents[joint]].get('name') if joint in parents else None,
            'child_node_indices': node.get('children', []),
            'local_translation': node.get('translation', [0, 0, 0]),
            'local_rotation_xyzw': node.get('rotation', [0, 0, 0, 1]),
            'local_scale': node.get('scale', [1, 1, 1]), 'local_matrix_column_major_if_present': node.get('matrix'),
            'inverse_bind_matrix_column_major': binds[index]})
    primitive = doc['meshes'][0]['primitives'][0]
    attributes = primitive['attributes']
    weights = accessor(doc, binary, attributes['WEIGHTS_0'])
    indices = accessor(doc, binary, attributes['JOINTS_0'])
    if len(weights) != len(indices):
        raise ValueError('Weight/joint counts differ')
    counts = [{'joint': nodes[j]['name'], 'influenced_vertices': 0, 'dominant_vertices': 0,
               'weight_sum': 0.0} for j in joints]
    sums = []
    for ji, w in zip(indices, weights):
        sums.append(sum(w))
        for joint_index, weight in zip(ji, w):
            if joint_index >= len(joints) or not math.isfinite(weight) or weight < 0:
                raise ValueError('Invalid joint index or weight')
            if weight > 0:
                counts[joint_index]['influenced_vertices'] += 1
                counts[joint_index]['weight_sum'] += weight
        if max(w) > 0:
            counts[ji[max(range(len(w)), key=lambda i: w[i])]]['dominant_vertices'] += 1
    return {'source_sha256': sha(data), 'asset': doc.get('asset'), 'coordinate_system': 'glTF: right-handed, +Y up, metres by convention; facing unknown',
        'node_count': len(nodes), 'skin_count': len(doc['skins']), 'skin_name': skin.get('name'),
        'joints': bone_data, 'meshes': doc['meshes'], 'materials': doc.get('materials', []),
        'images': doc.get('images', []), 'animations': doc.get('animations', []),
        'skinning': {'vertices': len(weights), 'min_sum': min(sums), 'max_sum': max(sums),
                     'zero_sum_vertices': sum(s <= 1e-8 for s in sums), 'per_joint': counts},
        'notes': ['Parent names and transforms are factual; no anatomical assignments are made.',
                  'Column-major glTF inverse bind matrices and local TRS are preserved.',
                  'Weight statistics do not assess deformation or ground contact.']}


def mul(a, b):
    x,y,z,w = a; X,Y,Z,W = b
    return (w*X+x*W+y*Z-z*Y, w*Y-x*Z+y*W+z*X, w*Z+x*Y-y*X+z*W, w*W-x*X-y*Y-z*Z)


def make_idle(doc, binary):
    # Bone_017 is a weighted interior joint. Its role and safe axes are unknown.
    # This 1-degree local rotation is a diagnostic prototype, not an approved idle.
    matches = [i for i, n in enumerate(doc['nodes']) if n.get('name') == 'Bone_017']
    if len(matches) != 1 or matches[0] not in doc['skins'][0]['joints']:
        raise ValueError('Expected one skinned Bone_017')
    joint = matches[0]
    node = doc['nodes'][joint]
    if 'matrix' in node or doc.get('animations'):
        raise ValueError('Unexpected matrix transform or source animations')
    rest = node.get('rotation', [0, 0, 0, 1])
    length = math.sqrt(sum(v*v for v in rest))
    rest = tuple(v / length for v in rest)
    times = [i / 30 for i in range(73)]
    rotations = []
    for i in range(73):
        angle = math.radians(1.0) * math.sin(2 * math.pi * i / 72)
        q = mul(rest, (math.sin(angle/2), 0, 0, math.cos(angle/2)))
        rotations.append(q)
    rotations[-1] = rotations[0]
    out = bytearray(binary)
    while len(out) % 4:
        out.append(0)
    time_offset = len(out)
    out.extend(struct.pack('<' + 'f'*len(times), *times))
    rot_offset = len(out)
    for q in rotations:
        out.extend(struct.pack('<4f', *q))
    views = doc.setdefault('bufferViews', [])
    tv = len(views); views.append({'buffer': 0, 'byteOffset': time_offset, 'byteLength': len(times)*4})
    rv = len(views); views.append({'buffer': 0, 'byteOffset': rot_offset, 'byteLength': len(rotations)*16})
    accessors = doc.setdefault('accessors', [])
    ta = len(accessors); accessors.append({'bufferView': tv, 'componentType': 5126, 'count': len(times), 'type': 'SCALAR', 'min': [0.0], 'max': [2.4]})
    ra = len(accessors); accessors.append({'bufferView': rv, 'componentType': 5126, 'count': len(rotations), 'type': 'VEC4'})
    doc['animations'] = [{'name': 'idle_prototype', 'samplers': [{'input': ta, 'output': ra, 'interpolation': 'LINEAR'}],
                          'channels': [{'sampler': 0, 'target': {'node': joint, 'path': 'rotation'}}]}]
    doc['buffers'][0]['byteLength'] = len(out)
    return bytes(out)


def serialize(doc, binary):
    text = json.dumps(doc, separators=(',', ':'), ensure_ascii=False).encode('utf-8')
    text += b' ' * (-len(text) % 4)
    binary += b'\x00' * (-len(binary) % 4)
    return (struct.pack('<4sII', b'glTF', 2, 12 + 8 + len(text) + 8 + len(binary))
            + struct.pack('<I4s', len(text), b'JSON') + text
            + struct.pack('<I4s', len(binary), b'BIN\x00') + binary)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--source', required=True, type=Path)
    parser.add_argument('--output', required=True, type=Path)
    parser.add_argument('--report', required=True, type=Path)
    args = parser.parse_args()
    source = args.source.resolve(strict=True)
    out = args.output.resolve(); report = args.report.resolve()
    if len({source, out, report}) != 3:
        raise ValueError('Source, output, and report must be distinct files')
    data = source.read_bytes()
    if sha(data) != EXPECTED_SHA:
        raise ValueError('Source hash differs from the known original; aborting')
    doc, binary = read_glb(data)
    original = json.loads(json.dumps(doc))
    report_data = inspect(doc, binary, data)
    new_binary = make_idle(doc, binary)
    # Validate the full original binary prefix and structural source data.
    assert new_binary[:len(binary)] == binary
    for key in ('nodes', 'skins', 'meshes', 'materials', 'images', 'textures'):
        assert doc.get(key) == original.get(key), key
    assert doc['bufferViews'][:len(original['bufferViews'])] == original['bufferViews']
    assert doc['accessors'][:len(original['accessors'])] == original['accessors']
    generated = serialize(doc, new_binary)
    out.parent.mkdir(parents=True, exist_ok=True); report.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(generated)
    report_data['prototype'] = {'sha256': sha(generated), 'name': 'idle_prototype', 'target_node': 'Bone_017',
        'channel': 'rotation', 'duration_seconds': 2.4, 'sample_rate_fps': 30, 'local_axis': 'X',
        'max_offset_degrees': 1.0, 'quality': 'diagnostic only; deformation and visual quality unverified'}
    report.write_text(json.dumps(report_data, indent=2), encoding='utf-8')
    if sha(source.read_bytes()) != EXPECTED_SHA:
        raise RuntimeError('Source changed during run')
    print('Wrote', out, 'and', report)
    print('Original sha256:', EXPECTED_SHA, 'prototype sha256:', sha(generated))


if __name__ == '__main__':
    main()
