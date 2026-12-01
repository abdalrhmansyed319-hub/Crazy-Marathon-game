import * as THREE from 'three';
import {GLTFLoader} from 'three/examples/jsm/loaders/GLTFLoader.js';
import {retargetClip} from 'three/examples/jsm/utils/SkeletonUtils.js';
import fs from 'fs';
// Diagnostic only. Output is JSON rotations, never a production GLB.
const [sourcePath, binPath, targetPath, outputPath] = process.argv.slice(2);
if (!sourcePath || !binPath || !targetPath || !outputPath || !outputPath.endsWith('.json')) throw new Error('Usage: node retarget_trial.mjs source.gltf source.bin target-skeleton.json output.json');
if (fs.existsSync(outputPath)) throw new Error('Refusing to overwrite any existing output');
const json=JSON.parse(fs.readFileSync(sourcePath,'utf8'));
json.buffers[0].uri='data:application/octet-stream;base64,'+fs.readFileSync(binPath).toString('base64');
globalThis.ProgressEvent = class ProgressEvent {};
const data=await new GLTFLoader().parseAsync(JSON.stringify(json),'');
let src; data.scene.traverse(n=>{if(n.isSkinnedMesh)src=n});
const t=JSON.parse(fs.readFileSync('/tmp/toast-retarget/target-skeleton.json')); const jointSet=new Set(t.joints);
const nodes=t.nodes.map((n,i)=>{const o=jointSet.has(i)?new THREE.Bone():new THREE.Object3D();o.name=n.name||'node_'+i;if(n.translation)o.position.fromArray(n.translation);if(n.rotation)o.quaternion.fromArray(n.rotation).normalize();if(n.scale)o.scale.fromArray(n.scale);return o});
for(let i=0;i<t.nodes.length;i++)for(const child of t.nodes[i].children||[])nodes[i].add(nodes[child]);
const target=new THREE.SkinnedMesh(new THREE.BufferGeometry(),new THREE.MeshBasicMaterial());const parent=new Set(t.nodes.flatMap(n=>n.children||[]));for(let i=0;i<nodes.length;i++)if(!parent.has(i))target.add(nodes[i]);target.updateMatrixWorld(true);
const inv=t.binds.map(v=>new THREE.Matrix4().fromArray(v));const skel=new THREE.Skeleton(t.joints.map(i=>nodes[i]),inv);target.bind(skel,new THREE.Matrix4()); target.updateMatrixWorld(true);src.updateMatrixWorld(true);
// Trial only: a provisional map, never a verified anatomy map. Character faces +Z.
const names={Bone_001:'DEF-hips',Bone_005:'DEF-spine.001',Bone_004:'DEF-spine.002',Bone_003:'DEF-spine.003',Bone_017:'DEF-head',Bone_028:'DEF-upper_arm.L',Bone_026:'DEF-forearm.L',Bone_025:'DEF-hand.L',Bone_023:'DEF-upper_arm.R',Bone_021:'DEF-forearm.R',Bone_020:'DEF-hand.R',Bone_010:'DEF-thigh.L',Bone_009:'DEF-shin.L',Bone_008:'DEF-foot.L',Bone_015:'DEF-thigh.R',Bone_014:'DEF-shin.R',Bone_013:'DEF-foot.R'};
for(const k in names) names[k]=names[k].replaceAll('.', '');
const offsets={}; for(const b of skel.bones){const srcBone=src.skeleton.getBoneByName(names[b.name]);if(srcBone){const sw=new THREE.Matrix4().extractRotation(srcBone.matrixWorld),tw=new THREE.Matrix4().extractRotation(b.matrixWorld);offsets[b.name]=sw.invert().multiply(tw)}}
console.log("source actual bones:",src.skeleton.bones.map(b=>b.name).join(","));
console.log('source',src.skeleton.bones.length,'target',skel.bones.length,'mapped',Object.keys(offsets).length,'source clips',data.animations.length);
const results={};
for(const name of ['A_TPose','Walk_Loop','Sprint_Loop','Jump_Start','Jump_Loop','Jump_Land','Punch_Cross']){
 src.skeleton.pose(); target.skeleton.pose();src.updateMatrixWorld(true);target.updateMatrixWorld(true);
 const clip=data.animations.find(x=>x.name===name);
 try {const res=retargetClip(target,src,clip,{names,localOffsets:offsets,fps:30,hip:'DEF-hips',hipInfluence:new THREE.Vector3(0,0,0)});results[name]={duration:res.duration,tracks:res.tracks.map(tr=>({name:tr.name,times:Array.from(tr.times),values:Array.from(tr.values)}))};let bad=0,max=0;for(const tr of res.tracks) for(const v of tr.values){if(!Number.isFinite(v))bad++;max=Math.max(max,Math.abs(v))} console.log(name,'duration',res.duration.toFixed(3),'tracks',res.tracks.length,'nonfinite',bad,'maxAbs',max.toFixed(3),'targets',res.tracks.map(t=>t.name).slice(0,4).join(','));}
 catch(e){console.log(name,'ERROR',e.stack)}
}

fs.writeFileSync(outputPath,JSON.stringify(results));
