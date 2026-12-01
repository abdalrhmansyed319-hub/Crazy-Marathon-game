// Measures actual name-based detection on the original skeleton; no animation output.
import fs from 'node:fs';
import {canonicalizeBoneName, MIN_COVERAGE} from '@three-ws/retarget';
const path = process.argv[2];
if (!path) throw new Error('Usage: node canonical_check.mjs target-skeleton.json');
const data = JSON.parse(fs.readFileSync(path, 'utf8'));
const rows = data.joints.map(i => data.nodes[i].name);
const detected = rows.map(name => [name, canonicalizeBoneName(name)]).filter(x => x[1] != null);
console.log(JSON.stringify({joints: rows.length, detected, detectionCount: detected.length, clipCoverageGate: MIN_COVERAGE}, null, 2));
