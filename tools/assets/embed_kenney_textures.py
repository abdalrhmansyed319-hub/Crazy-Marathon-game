"""Embed the kit's referenced colormap in working GLB copies; never modify source files."""
import json, struct
from pathlib import Path
ROOT = Path('godot/assets/external/kenney/fantasy-town-kit')
for name in ('lantern', 'cart', 'fence-broken'):
    source = ROOT / (name + '.glb')
    data = source.read_bytes()
    magic, version, size = struct.unpack_from('<4sII', data)
    if magic != b'glTF' or version != 2 or size != len(data): raise ValueError(source)
    offset = 12
    chunks = []
    while offset < len(data):
        length, tag = struct.unpack_from('<II', data, offset); offset += 8
        chunks.append((tag, data[offset:offset+length])); offset += length
    if len(chunks) != 2 or chunks[0][0] != 0x4e4f534a or chunks[1][0] != 0x004e4942:
        raise ValueError('unexpected GLB chunks')
    doc = json.loads(chunks[0][1]); binary = bytearray(chunks[1][1])
    for image in doc.get('images', []):
        uri = image.get('uri')
        if not uri: continue
        if uri != 'Textures/colormap.png': raise ValueError('unexpected URI: '+uri)
        tex = (ROOT / uri).read_bytes()
        while len(binary)%4: binary.append(0)
        start = len(binary); binary.extend(tex)
        index = len(doc.setdefault('bufferViews', []))
        doc['bufferViews'].append({'buffer': 0, 'byteOffset': start, 'byteLength': len(tex)})
        image.pop('uri'); image['bufferView'] = index; image['mimeType'] = 'image/png'
    while len(binary)%4: binary.append(0)
    doc['buffers'][0]['byteLength'] = len(binary)
    encoded = json.dumps(doc, separators=(',', ':')).encode()
    encoded += b' ' * (-len(encoded)%4)
    body = struct.pack('<II',len(encoded),0x4e4f534a)+encoded+struct.pack('<II',len(binary),0x004e4942)+binary
    out = struct.pack('<4sII',b'glTF',2,len(body)+12)+body
    (ROOT/'prepared'/(name+'.glb')).write_bytes(out)
    print(name, len(data), '->',len(out),'bytes')
