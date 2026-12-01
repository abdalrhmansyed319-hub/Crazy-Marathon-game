"""Read the protected original GLB and write skeleton metadata, never an animated asset."""
import json, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'tools/gltf'))
import toast_pipeline as gltf
if len(sys.argv)!=2:raise SystemExit('Usage: prepare_skeleton.py new-skeleton.json')
out=Path(sys.argv[1]).resolve()
if out.exists() or out.suffix.lower()!='.json':raise SystemExit('Expected a new JSON file')
raw=(ROOT/'google_drive/super Toast character.glb').read_bytes()
if gltf.sha(raw)!=gltf.EXPECTED_SHA:raise ValueError('Unexpected source hash')
doc,binary=gltf.read_glb(raw)
out.write_text(json.dumps({'nodes':doc['nodes'],'joints':doc['skins'][0]['joints'],'binds':gltf.accessor(doc,binary,doc['skins'][0]['inverseBindMatrices'])}))
