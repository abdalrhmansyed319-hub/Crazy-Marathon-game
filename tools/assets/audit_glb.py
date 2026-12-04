"""Read-only GLB inspection. No DCC dependencies; output may be added to an asset catalog."""
import argparse, hashlib, json, struct
from pathlib import Path

def inspect(path):
    path=Path(path); data=path.read_bytes()
    if len(data)<20: raise ValueError(f'{path}: truncated')
    magic,version,length=struct.unpack_from('<4sII',data)
    if magic!=b'glTF' or version!=2 or length!=len(data): raise ValueError(f'{path}: invalid GLB header')
    size,tag=struct.unpack_from('<II',data,12)
    if tag!=0x4e4f534a or size>len(data)-20: raise ValueError(f'{path}: invalid JSON chunk')
    doc=json.loads(data[20:20+size]); primitives=[]
    for mesh in doc.get('meshes',[]):
        for p in mesh.get('primitives',[]):
            acc=doc['accessors'][p['attributes']['POSITION']]
            count=doc['accessors'][p['indices']]['count'] if 'indices' in p else acc['count']
            primitives.append({'vertices':acc['count'], 'triangles':count//3 if p.get('mode',4)==4 else None, 'min':acc.get('min'), 'max':acc.get('max')})
    return {'file':str(path),'sha256':hashlib.sha256(data).hexdigest(),'bytes':len(data),'meshes':len(doc.get('meshes',[])), 'materials':len(doc.get('materials',[])), 'images':[i.get('uri','embedded') for i in doc.get('images',[])], 'primitives':primitives}

if __name__=='__main__':
    parser=argparse.ArgumentParser();parser.add_argument('paths', nargs='+');args=parser.parse_args()
    print(json.dumps([inspect(p) for p in args.paths],indent=2))
