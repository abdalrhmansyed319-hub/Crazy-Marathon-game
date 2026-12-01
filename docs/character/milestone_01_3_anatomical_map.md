# Milestone 01.3 — anatomical rig diagnosis (approval blocked)

**Decision: no skeletal movement is approved.** Experimental six-clip asset and controller are preserved but rejected for production. No clips have been added or reconstructed. Original and approved Idle are unchanged. A complete *candidate* map follows; it is not a confirmed anatomical retarget map.

## Method and conventions

Source glTF is Y-up; image inspection suggests the face is +Z. +X/−X refer to source coordinates, not verified character-left/right. Each joint was independently perturbed numerically by +5° around each of its three **local** axes, all descendants included; per-axis counts are in [rig probe JSON](../milestone_01_1_rig_probe.json). Selected +15° single-joint rendered approximations and neutral comparisons are in [anatomy_stills](anatomy_stills/). No clip or root correction was created for these tests. The CPU stills are not Godot renders and do not prove acceptable deformation.

Indices below are (skin joint index / glTF node index); `JOINTS_0` refers to the former. Matrices below are row-major 4×4 transforms using column vectors: local is relative to the glTF parent, global includes ancestors. The axes are normalized columns of the global rest basis (local X/Y/Z expressed in source coordinates). Child distances are not known bone lengths. Confirmed means independently established fact, probable means anatomical hypothesis, unknown means insufficient evidence. Appropriateness is not established for any joint without movement review.

Every entry below gives the specific weight influence evidence, but the +5° counts include descendants and cannot be interpreted as direct weights. Near-joint weights in [weight diagnostics JSON](anatomical_weight_diagnostics.json) are averages of surface vertices within a 0.12-unit sphere; absent surface vertices are not proof of absent weights.

## Findings and unresolved defects

- Confirmed structural facts: 29 skin joints, one hierarchy; `Bone_001` branches to the two leg-like chains and central chain, `Bone_002` to two arm-like chains and upper chain. The neutral CPU reconstruction error is 4.83e-7 units. These facts are not confirmation that this is a correct human-style skeleton.
- Candidate elbows 022/027 have only 2% mean direct weight in their nearby surface spheres; candidate forearm joints 021/026 have 33%/36%, with proximal arm 023/028 still averaging 64%/61% near those locations. Knee candidates 009/014 have 6%/4% mean nearby weights while their proximal and distal neighbors dominate. This suggests possible stiffness or non-obvious bending pivots, but a vertex may follow descendants via parents and the sphere is not a segmented elbow/knee. Visual deformation and actual usable hinge axes remain unconfirmed.
- At +5° local X, shoulder candidates 023 and 028 move 19,022 and 14,725 vertices; affected bounds cross the body center and extend high on the toast. +15° CPU stills show arm movement and body/face response. Broad effects are a **high-risk weight assignment**, not proof that all such deformation is erroneous.
- Pelvis candidate 001 moves almost the entire mesh at +5°, consistent with its position high in the hierarchy, not proof of independent pelvis control. In neutral, nearby surface samples blend root, 001 and proximal legs. We cannot conclude the joint supplies anatomically believable hip motion.
- No separate finger branches, facial blend shapes, or demonstrable separate neck/head joint were identified; upper bread and face form the main body, so human anatomical assumptions may be inappropriate. The ± axis signs, anatomical left/right and safe ranges are unknown.
- All rest/global-basis and inverse-bind checks are numerically near identity/orthonormal (see JSON). That rules out obvious matrix/bind inconsistency under this test; it does **not** prove correct hinge orientation, rest placement or deformation.
- Defective joints: **none conclusively isolated yet**. Defective six-clip movement: user reports disconnected/uncoordinated articulation; the existing generated experiments must not be used as approved production motion. The shoulder and elbow/knee weight patterns above are diagnostic risks, not a proven diagnosis of the visible failure.

## Neutral-versus-posed diagnostic stills

These are static **approximate CPU renders, not Godot captures**. They show isolated probes, not repaired movement. The skin is drawn with flat per-triangle color and painter sorting; occlusion and deformation appearance are approximate. Compare each with the corresponding neutral view:

| View / candidate | Neutral | Single-joint +15° local X |
|---|---|---|
| Negative / positive shoulder | [front](anatomy_stills/neutral_front.png) | [023](anatomy_stills/Bone_023_localX_plus15_front.png) / [028](anatomy_stills/Bone_028_localX_plus15_front.png) |
| Negative elbow candidates | [front](anatomy_stills/neutral_front.png), [side](anatomy_stills/neutral_side.png) | [022](anatomy_stills/Bone_022_localX_plus15_front.png), [021 front](anatomy_stills/Bone_021_localX_plus15_front.png), [021 side](anatomy_stills/Bone_021_localX_plus15_side.png) |
| Positive elbow candidates | [front](anatomy_stills/neutral_front.png), [side](anatomy_stills/neutral_side.png) | [027](anatomy_stills/Bone_027_localX_plus15_front.png), [026 front](anatomy_stills/Bone_026_localX_plus15_front.png), [026 side](anatomy_stills/Bone_026_localX_plus15_side.png) |
| Positive / negative knee | [side](anatomy_stills/neutral_side.png) | [009](anatomy_stills/Bone_009_localX_plus15_side.png) / [014](anatomy_stills/Bone_014_localX_plus15_side.png) |
| Positive / negative hip | [front](anatomy_stills/neutral_front.png) | [010](anatomy_stills/Bone_010_localX_plus15_front.png) / [015](anatomy_stills/Bone_015_localX_plus15_front.png) |
| Pelvis / torso candidates | [front](anatomy_stills/neutral_front.png) | [001](anatomy_stills/Bone_001_localX_plus15_front.png), [005](anatomy_stills/Bone_005_localX_plus15_front.png), [002](anatomy_stills/Bone_002_localX_plus15_front.png) |

## Full joint mapping

### Bone_000 — skin 0, node 28
- Parent: `SmartRigArmature`. Candidate: skeleton root; possible pelvis; region: whole body; anatomical confidence: **unknown**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 47372/47373/47373 vertices (including descendants); directly weighted >0.05: 1306 vertices.
- Surface vertices in 0.12 sphere: 29; mean direct weights: Bone_000 0.544, Bone_015 0.194, Bone_010 0.147, Bone_001 0.113.
- Local rest matrix rows: `[0.371391, 0.928477, 0.000000, 0.003320]; [0.000000, -0.000000, 1.000000, 0.554492]; [0.928477, -0.371391, -0.000000, 0.003320]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.371391, 0.928477, 0.000000, 0.003320]; [0.000000, -0.000000, 1.000000, 0.554492]; [0.928477, -0.371391, -0.000000, 0.003320]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.371391, 0.000000, 0.928477]; [0.928477, -0.000000, -0.371391]; [0.000000, 1.000000, -0.000000]`.

### Bone_001 — skin 1, node 27
- Parent: `Bone_000`. Candidate: pelvic branch / common trunk; region: trunk and both legs; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 47365/47363/47359 vertices (including descendants); directly weighted >0.05: 818 vertices.
- Surface vertices in 0.12 sphere: 184; mean direct weights: Bone_010 0.559, Bone_000 0.266, Bone_001 0.152, Bone_015 0.022.
- Local rest matrix rows: `[-0.393255, -0.058373, 0.917575, -0.000000]; [0.709675, -0.653776, 0.262562, 0.071522]; [0.584561, 0.754434, 0.298526, 0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.512866, -0.628694, 0.584561, 0.069727]; [0.584561, 0.754434, 0.298526, 0.554492]; [-0.628694, 0.188608, 0.754434, -0.023242]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.512866, 0.584561, -0.628694]; [-0.628694, 0.754434, 0.188608]; [0.584561, 0.298526, 0.754434]`.

### Bone_005 — skin 2, node 16
- Parent: `Bone_001`. Candidate: lower central body / spine candidate; region: central body and descendants; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 32635/32676/32608 vertices (including descendants); directly weighted >0.05: 774 vertices.
- Surface vertices in 0.12 sphere: 0; mean direct weights: none within sphere.
- Local rest matrix rows: `[0.512866, 0.584562, -0.628695, -0.000000]; [-0.628694, 0.754434, 0.188608, 0.105626]; [0.584562, 0.298526, 0.754434, -0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[1.000000, 0.000000, -0.000000, 0.003320]; [-0.000000, 1.000000, 0.000000, 0.634180]; [0.000000, 0.000000, 1.000000, -0.003320]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[1.000000, -0.000000, 0.000000]; [0.000000, 1.000000, 0.000000]; [-0.000000, 0.000000, 1.000000]`.

### Bone_004 — skin 3, node 15
- Parent: `Bone_005`. Candidate: middle central body / spine candidate; region: central body and descendants; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 32618/32629/32619 vertices (including descendants); directly weighted >0.05: 966 vertices.
- Surface vertices in 0.12 sphere: 0; mean direct weights: none within sphere.
- Local rest matrix rows: `[0.996552, -0.058722, 0.058621, 0.000000]; [0.058621, 0.998274, 0.003448, 0.099609]; [-0.058722, 0.000000, 0.998274, -0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.996552, -0.058722, 0.058620, 0.003320]; [0.058621, 0.998274, 0.003448, 0.733789]; [-0.058722, 0.000000, 0.998274, -0.003320]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.996552, 0.058621, -0.058722]; [-0.058722, 0.998274, 0.000000]; [0.058620, 0.003448, 0.998274]`.

### Bone_003 — skin 4, node 14
- Parent: `Bone_004`. Candidate: middle/upper central body; region: central body and descendants; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 32602/32711/32707 vertices (including descendants); directly weighted >0.05: 2200 vertices.
- Surface vertices in 0.12 sphere: 0; mean direct weights: none within sphere.
- Local rest matrix rows: `[0.150630, -0.398890, 0.904543, -0.000000]; [0.919206, 0.393251, 0.020346, 0.113086]; [-0.363829, 0.828396, 0.425897, -0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.074805, -0.372046, 0.925195, -0.003320]; [0.925195, 0.372046, 0.074805, 0.846680]; [-0.372046, 0.850390, 0.372046, -0.003320]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.074805, 0.925195, -0.372046]; [-0.372046, 0.372046, 0.850390]; [0.925195, 0.074805, 0.372046]`.

### Bone_002 — skin 5, node 13
- Parent: `Bone_003`. Candidate: upper trunk branching point / chest candidate; region: body and arms; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 32753/32743/32550 vertices (including descendants); directly weighted >0.05: 2123 vertices.
- Surface vertices in 0.12 sphere: 42; mean direct weights: Bone_002 0.333, Bone_023 0.322, Bone_003 0.243, Bone_028 0.098.
- Local rest matrix rows: `[-0.122100, 0.838285, 0.531385, -0.000000]; [-0.145080, -0.544714, 0.825977, 0.124943]; [0.981857, 0.023759, 0.188129, 0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.953252, 0.287348, -0.093495, -0.049805]; [-0.093496, 0.574696, 0.813009, 0.893164]; [0.287348, -0.766261, 0.574696, 0.102930]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.953252, -0.093496, 0.287348]; [0.287348, 0.574696, -0.766261]; [-0.093495, 0.813009, 0.574696]`.

### Bone_018 — skin 6, node 2
- Parent: `Bone_002`. Candidate: upper body / possible neck base; region: upper body; anatomical confidence: **unknown**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 17302/17665/17106 vertices (including descendants); directly weighted >0.05: 1165 vertices.
- Surface vertices in 0.12 sphere: 0; mean direct weights: none within sphere.
- Local rest matrix rows: `[0.953252, -0.103017, 0.284074, -0.000000]; [0.287348, 0.599905, -0.746690, 0.138660]; [-0.093495, 0.793412, 0.601462, -0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[1.000000, -0.000000, -0.000000, -0.009961]; [-0.000000, 0.999445, 0.033315, 0.972851]; [0.000000, -0.033315, 0.999445, -0.003320]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[1.000000, -0.000000, 0.000000]; [-0.000000, 0.999445, -0.033315]; [-0.000000, 0.033315, 0.999445]`.

### Bone_017 — skin 7, node 1
- Parent: `Bone_018`. Candidate: upper bread body / head candidate; region: upper face and bread; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 17476/17513/17537 vertices (including descendants); directly weighted >0.05: 17218 vertices.
- Surface vertices in 0.12 sphere: 0; mean direct weights: none within sphere.
- Local rest matrix rows: `[0.995318, -0.072442, 0.063994, 0.000000]; [0.066372, 0.993510, 0.092366, 0.199329]; [-0.070270, -0.087686, 0.993667, 0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.995318, -0.072442, 0.063994, -0.009961]; [0.063994, 0.990038, 0.125419, 1.172070]; [-0.072442, -0.120736, 0.990038, -0.009961]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.995318, 0.063994, -0.072442]; [-0.072442, 0.990038, -0.120736]; [0.063994, 0.125419, 0.990038]`.

### Bone_016 — skin 8, node 0
- Parent: `Bone_017`. Candidate: upper body terminus / possible head; region: upper bread surface; anatomical confidence: **unknown**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 13688/13514/13797 vertices (including descendants); directly weighted >0.05: 12483 vertices.
- Surface vertices in 0.12 sphere: 0; mean direct weights: none within sphere.
- Local rest matrix rows: `[1.000000, 0.000000, -0.000000, -0.000000]; [-0.000000, 1.000000, -0.000000, 0.275005]; [0.000000, 0.000000, 1.000000, -0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.995318, -0.072442, 0.063994, -0.029883]; [0.063994, 0.990038, 0.125418, 1.444336]; [-0.072442, -0.120736, 0.990038, -0.043164]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.995318, 0.063994, -0.072442]; [-0.072442, 0.990038, -0.120736]; [0.063994, 0.125418, 0.990038]`.

### Bone_023 — skin 9, node 7
- Parent: `Bone_002`. Candidate: negative-X proximal arm / shoulder; region: arm and broad bread body; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 19022/19044/18727 vertices (including descendants); directly weighted >0.05: 16509 vertices.
- Surface vertices in 0.12 sphere: 0; mean direct weights: none within sphere.
- Local rest matrix rows: `[-0.122821, -0.860803, -0.493895, -0.139310]; [0.565269, -0.469725, 0.678108, 0.090320]; [-0.815712, -0.195898, 0.544277, -0.006354]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.121615, -0.937222, -0.326841, -0.156055]; [-0.326841, -0.348734, 0.878385, 0.952930]; [-0.937222, 0.000000, -0.348733, -0.009961]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.121615, -0.326840, -0.937222]; [-0.937222, -0.348734, 0.000000]; [-0.326841, 0.878385, -0.348733]`.

### Bone_022 — skin 10, node 6
- Parent: `Bone_023`. Candidate: negative-X upper-arm / elbow junction; region: arm and downstream hand; anatomical confidence: **unknown**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 2481/2322/2483 vertices (including descendants); directly weighted >0.05: 114 vertices.
- Surface vertices in 0.12 sphere: 796; mean direct weights: Bone_023 0.885, Bone_021 0.085, Bone_022 0.023, Bone_015 0.006.
- Local rest matrix rows: `[0.611741, 0.247220, 0.751435, -0.000000]; [-0.645366, 0.705301, 0.293348, 0.304674]; [-0.457466, -0.664404, 0.591009, 0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.828767, -0.413803, -0.376713, -0.441602]; [-0.376712, -0.910366, 0.171233, 0.846679]; [-0.413803, -0.000000, -0.910367, -0.009961]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.828767, -0.376712, -0.413803]; [-0.413803, -0.910366, -0.000000]; [-0.376713, 0.171233, -0.910366]`.

### Bone_021 — skin 11, node 5
- Parent: `Bone_022`. Candidate: negative-X elbow / forearm candidate; region: distal arm and hand; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 2402/2203/2416 vertices (including descendants); directly weighted >0.05: 2128 vertices.
- Surface vertices in 0.12 sphere: 1051; mean direct weights: Bone_023 0.639, Bone_021 0.330, Bone_022 0.020, Bone_015 0.007.
- Local rest matrix rows: `[0.991895, 0.084890, 0.094545, -0.000000]; [-0.088118, 0.995643, 0.030502, 0.080239]; [-0.091544, -0.038586, 0.995053, -0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.892999, -0.327110, -0.309115, -0.474805]; [-0.309115, -0.944986, 0.107001, 0.773633]; [-0.327111, -0.000000, -0.944986, -0.009961]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.892999, -0.309115, -0.327111]; [-0.327110, -0.944986, -0.000000]; [-0.309115, 0.107001, -0.944986]`.

### Bone_020 — skin 12, node 4
- Parent: `Bone_021`. Candidate: negative-X wrist / hand candidate; region: hand region; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 1417/1568/1559 vertices (including descendants); directly weighted >0.05: 1826 vertices.
- Surface vertices in 0.12 sphere: 1582; mean direct weights: Bone_021 0.416, Bone_020 0.197, Bone_019 0.183, Bone_015 0.180.
- Local rest matrix rows: `[0.949152, -0.245717, -0.196807, 0.000000]; [0.297331, 0.905120, 0.303894, 0.182708]; [0.103462, -0.346959, 0.932156, -0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.718350, -0.408249, -0.563299, -0.534570]; [-0.563300, -0.816496, -0.126598, 0.600977]; [-0.408248, 0.408248, -0.816497, -0.009961]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.718350, -0.563300, -0.408248]; [-0.408249, -0.816496, 0.408248]; [-0.563299, -0.126598, -0.816497]`.

### Bone_019 — skin 13, node 3
- Parent: `Bone_020`. Candidate: negative-X distal hand end; region: hand region; anatomical confidence: **unknown**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 1110/1188/1108 vertices (including descendants); directly weighted >0.05: 1557 vertices.
- Surface vertices in 0.12 sphere: 1794; mean direct weights: Bone_019 0.434, Bone_020 0.223, Bone_021 0.192, Bone_015 0.136.
- Local rest matrix rows: `[1.000000, 0.000000, -0.000000, -0.000000]; [-0.000000, 1.000000, 0.000001, 0.065065]; [0.000000, -0.000001, 1.000000, 0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.718350, -0.408248, -0.563299, -0.561133]; [-0.563300, -0.816496, -0.126599, 0.547852]; [-0.408248, 0.408248, -0.816497, 0.016602]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.718350, -0.563299, -0.408248]; [-0.408248, -0.816496, 0.408248]; [-0.563299, -0.126599, -0.816497]`.

### Bone_028 — skin 14, node 12
- Parent: `Bone_002`. Candidate: positive-X proximal arm / shoulder; region: arm and broad bread body; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 14725/14763/14458 vertices (including descendants); directly weighted >0.05: 12128 vertices.
- Surface vertices in 0.12 sphere: 0; mean direct weights: none within sphere.
- Local rest matrix rows: `[0.354681, 0.926014, 0.129229, 0.150637]; [-0.495377, 0.068893, 0.865942, 0.185729]; [0.792972, -0.371150, 0.483161, -0.024116]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.121615, 0.937222, 0.326841, 0.149414]; [0.326841, -0.348734, 0.878385, 0.966211]; [0.937222, 0.000000, -0.348734, -0.009961]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.121615, 0.326841, 0.937222]; [0.937222, -0.348734, 0.000000]; [0.326841, 0.878385, -0.348734]`.

### Bone_027 — skin 15, node 11
- Parent: `Bone_028`. Candidate: positive-X upper-arm / elbow junction; region: arm and downstream hand; anatomical confidence: **unknown**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 2846/2732/2896 vertices (including descendants); directly weighted >0.05: 113 vertices.
- Surface vertices in 0.12 sphere: 830; mean direct weights: Bone_028 0.851, Bone_026 0.121, Bone_027 0.020, Bone_010 0.006.
- Local rest matrix rows: `[0.611741, -0.247220, -0.751435, 0.000000]; [0.645366, 0.705301, 0.293349, 0.304674]; [0.457466, -0.664404, 0.591009, -0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.828767, 0.413803, 0.376713, 0.434961]; [0.376712, -0.910367, 0.171233, 0.859961]; [0.413803, -0.000000, -0.910367, -0.009961]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.828767, 0.376712, 0.413803]; [0.413803, -0.910366, -0.000000]; [0.376713, 0.171233, -0.910366]`.

### Bone_026 — skin 16, node 10
- Parent: `Bone_027`. Candidate: positive-X elbow / forearm candidate; region: distal arm and hand; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 2703/2644/2775 vertices (including descendants); directly weighted >0.05: 2243 vertices.
- Surface vertices in 0.12 sphere: 921; mean direct weights: Bone_028 0.613, Bone_026 0.359, Bone_027 0.019, Bone_010 0.007.
- Local rest matrix rows: `[0.996732, -0.054093, -0.059996, 0.000000]; [0.055458, 0.998233, 0.021330, 0.080239]; [0.058736, -0.024588, 0.997971, -0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.871134, 0.358979, 0.335052, 0.468164]; [0.335051, -0.933346, 0.128866, 0.786914]; [0.358980, -0.000000, -0.933346, -0.009961]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.871134, 0.335051, 0.358980]; [0.358979, -0.933346, -0.000000]; [0.335052, 0.128866, -0.933345]`.

### Bone_025 — skin 17, node 9
- Parent: `Bone_026`. Candidate: positive-X wrist / hand candidate; region: hand region; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 1456/1527/1538 vertices (including descendants); directly weighted >0.05: 1862 vertices.
- Surface vertices in 0.12 sphere: 1478; mean direct weights: Bone_026 0.404, Bone_025 0.232, Bone_010 0.170, Bone_024 0.114.
- Local rest matrix rows: `[0.993517, 0.000405, -0.113685, 0.000000]; [0.030589, 0.962163, 0.270751, 0.184986]; [0.109493, -0.272473, 0.955913, -0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.913153, 0.254457, 0.318440, 0.534570]; [0.318440, -0.933008, -0.167609, 0.614258]; [0.254457, 0.254457, -0.933008, -0.009961]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.913153, 0.318439, 0.254457]; [0.254457, -0.933008, 0.254457]; [0.318439, -0.167609, -0.933008]`.

### Bone_024 — skin 18, node 8
- Parent: `Bone_025`. Candidate: positive-X distal hand end; region: hand region; anatomical confidence: **unknown**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 1059/1126/990 vertices (including descendants); directly weighted >0.05: 1423 vertices.
- Surface vertices in 0.12 sphere: 1777; mean direct weights: Bone_024 0.415, Bone_025 0.269, Bone_026 0.135, Bone_010 0.129.
- Local rest matrix rows: `[1.000000, 0.000000, 0.000000, 0.000000]; [-0.000000, 1.000000, 0.000000, 0.078292]; [-0.000000, -0.000000, 1.000000, 0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.913153, 0.254457, 0.318440, 0.554492]; [0.318440, -0.933008, -0.167609, 0.541211]; [0.254458, 0.254457, -0.933008, 0.009961]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.913152, 0.318440, 0.254458]; [0.254457, -0.933008, 0.254457]; [0.318440, -0.167609, -0.933008]`.

### Bone_010 — skin 19, node 21
- Parent: `Bone_001`. Candidate: positive-X proximal leg / hip candidate; region: leg, foot and nearby body; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 9568/9781/9830 vertices (including descendants); directly weighted >0.05: 4627 vertices.
- Surface vertices in 0.12 sphere: 643; mean direct weights: Bone_010 0.846, Bone_000 0.089, Bone_001 0.056, Bone_028 0.006.
- Local rest matrix rows: `[0.511414, -0.608215, 0.607068, 0.017907]; [-0.560620, -0.771541, -0.300714, -0.096023]; [0.651276, -0.186545, -0.735554, 0.074137]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.995457, 0.064084, 0.070425, 0.182617]; [0.070425, -0.993304, -0.091583, 0.514648]; [0.064084, 0.096126, -0.993304, 0.003320]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.995456, 0.070425, 0.064084]; [0.064084, -0.993304, 0.096126]; [0.070425, -0.091583, -0.993304]`.

### Bone_009 — skin 20, node 20
- Parent: `Bone_010`. Candidate: positive-X knee / lower-leg candidate; region: lower leg and foot; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 5955/5987/5950 vertices (including descendants); directly weighted >0.05: 1350 vertices.
- Surface vertices in 0.12 sphere: 673; mean direct weights: Bone_010 0.629, Bone_008 0.305, Bone_009 0.063, Bone_006 0.003.
- Local rest matrix rows: `[0.991875, 0.090382, 0.089525, -0.000000]; [-0.047612, 0.916327, -0.397590, 0.207247]; [-0.117969, 0.390097, 0.913185, 0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.976010, 0.176166, 0.127950, 0.195898]; [0.127950, -0.939552, 0.317601, 0.308789]; [0.176166, -0.293610, -0.939552, 0.023242]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.976009, 0.127950, 0.176166]; [0.176166, -0.939552, -0.293610]; [0.127950, 0.317601, -0.939552]`.

### Bone_008 — skin 21, node 19
- Parent: `Bone_009`. Candidate: positive-X distal leg / ankle candidate; region: foot and lower leg; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 5923/5928/5897 vertices (including descendants); directly weighted >0.05: 6024 vertices.
- Surface vertices in 0.12 sphere: 1621; mean direct weights: Bone_008 0.821, Bone_010 0.105, Bone_009 0.068, Bone_006 0.006.
- Local rest matrix rows: `[0.588384, 0.522964, 0.616695, -0.000000]; [-0.781587, 0.563268, 0.268050, 0.113086]; [-0.207184, -0.639717, 0.740160, 0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.410070, 0.527795, 0.743824, 0.215820]; [0.743824, -0.665481, 0.062134, 0.202539]; [0.527795, 0.527795, -0.665481, -0.009961]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.410070, 0.743824, 0.527795]; [0.527795, -0.665481, 0.527795]; [0.743824, 0.062134, -0.665481]`.

### Bone_007 — skin 22, node 18
- Parent: `Bone_008`. Candidate: positive-X foot candidate; region: distal foot; anatomical confidence: **unknown**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 1266/1564/1547 vertices (including descendants); directly weighted >0.05: 374 vertices.
- Surface vertices in 0.12 sphere: 262; mean direct weights: Bone_008 0.802, Bone_006 0.146, Bone_007 0.052.
- Local rest matrix rows: `[0.410070, 0.911667, 0.026553, 0.000000]; [0.527794, -0.260945, 0.808295, 0.289382]; [0.743825, -0.317443, -0.588179, -0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[1.000000, 0.000000, 0.000001, 0.368555]; [0.000000, 0.832050, -0.554700, 0.009961]; [-0.000001, 0.554700, 0.832050, 0.142774]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[1.000000, 0.000000, -0.000001]; [0.000000, 0.832050, 0.554700]; [0.000001, -0.554700, 0.832050]`.

### Bone_006 — skin 23, node 17
- Parent: `Bone_007`. Candidate: positive-X foot end candidate; region: front of foot; anatomical confidence: **unknown**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 1060/1491/1429 vertices (including descendants); directly weighted >0.05: 1663 vertices.
- Surface vertices in 0.12 sphere: 544; mean direct weights: Bone_008 0.494, Bone_006 0.451, Bone_007 0.055.
- Local rest matrix rows: `[1.000000, 0.000000, -0.000000, -0.000000]; [-0.000000, 1.000000, 0.000000, 0.071829]; [0.000000, -0.000000, 1.000000, 0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[1.000000, 0.000000, 0.000000, 0.368555]; [0.000000, 0.832050, -0.554700, 0.069726]; [-0.000000, 0.554700, 0.832050, 0.182617]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[1.000000, 0.000000, -0.000000]; [0.000000, 0.832050, 0.554700]; [0.000000, -0.554700, 0.832050]`.

### Bone_015 — skin 24, node 26
- Parent: `Bone_001`. Candidate: negative-X proximal leg / hip candidate; region: leg, foot and nearby body; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 14354/14440/14533 vertices (including descendants); directly weighted >0.05: 9215 vertices.
- Surface vertices in 0.12 sphere: 722; mean direct weights: Bone_015 0.951, Bone_000 0.035, Bone_023 0.008, Bone_001 0.005.
- Local rest matrix rows: `[0.503644, -0.709882, 0.492351, -0.170362]; [-0.724775, -0.657349, -0.206379, 0.115228]; [0.470152, -0.252902, -0.845575, -0.135566]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.988797, -0.098639, -0.112031, -0.169336]; [-0.112032, -0.986394, -0.120316, 0.501367]; [-0.098639, 0.131519, -0.986394, 0.003320]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.988797, -0.112032, -0.098639]; [-0.098639, -0.986394, 0.131519]; [-0.112031, -0.120316, -0.986394]`.

### Bone_014 — skin 25, node 25
- Parent: `Bone_015`. Candidate: negative-X knee / lower-leg candidate; region: lower leg and foot; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 6094/6120/6083 vertices (including descendants); directly weighted >0.05: 951 vertices.
- Surface vertices in 0.12 sphere: 934; mean direct weights: Bone_015 0.561, Bone_013 0.387, Bone_014 0.043, Bone_011 0.008.
- Local rest matrix rows: `[0.999277, 0.018104, -0.033430, 0.000000]; [-0.032116, 0.872549, -0.487469, 0.201967]; [0.020344, 0.488191, 0.872500, -0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.988971, -0.122859, -0.082719, -0.189258]; [-0.082719, -0.921442, 0.379606, 0.302148]; [-0.122859, -0.368577, -0.921443, 0.029883]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.988971, -0.082719, -0.122859]; [-0.122859, -0.921443, -0.368577]; [-0.082719, 0.379606, -0.921443]`.

### Bone_013 — skin 26, node 24
- Parent: `Bone_014`. Candidate: negative-X distal leg / ankle candidate; region: foot and lower leg; anatomical confidence: **probable**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 6060/6068/6049 vertices (including descendants); directly weighted >0.05: 6170 vertices.
- Surface vertices in 0.12 sphere: 1606; mean direct weights: Bone_013 0.772, Bone_015 0.162, Bone_014 0.059, Bone_011 0.008.
- Local rest matrix rows: `[0.546785, -0.507939, -0.665601, 0.000000]; [0.825922, 0.457674, 0.329223, 0.108102]; [0.137403, -0.729749, 0.669767, -0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.427916, -0.498202, -0.754110, -0.202539]; [-0.754110, -0.656721, 0.005945, 0.202539]; [-0.498202, 0.566138, -0.656721, -0.009961]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.427916, -0.754110, -0.498202]; [-0.498202, -0.656721, 0.566138]; [-0.754110, 0.005945, -0.656721]`.

### Bone_012 — skin 27, node 23
- Parent: `Bone_013`. Candidate: negative-X foot candidate; region: distal foot; anatomical confidence: **unknown**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 1556/1660/1670 vertices (including descendants); directly weighted >0.05: 588 vertices.
- Surface vertices in 0.12 sphere: 95; mean direct weights: Bone_013 0.745, Bone_011 0.197, Bone_012 0.058.
- Local rest matrix rows: `[0.374677, -0.885449, -0.274951, -0.000000]; [-0.639488, -0.461525, 0.614857, 0.293242]; [-0.671321, -0.054544, -0.739157, 0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.985175, -0.107833, 0.133426, -0.348633]; [0.133427, 0.970495, -0.200840, 0.009961]; [-0.107833, 0.215665, 0.970495, 0.156055]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.985175, 0.133427, -0.107833]; [-0.107833, 0.970495, 0.215666]; [0.133426, -0.200840, 0.970495]`.

### Bone_011 — skin 28, node 22
- Parent: `Bone_012`. Candidate: negative-X foot end candidate; region: front of foot; anatomical confidence: **unknown**. Influence appropriate: **unknown**, requires graphical deformation review.
- +5° local X/Y/Z moved >0.001: 1374/1596/1470 vertices (including descendants); directly weighted >0.05: 2035 vertices.
- Surface vertices in 0.12 sphere: 355; mean direct weights: Bone_011 0.476, Bone_013 0.467, Bone_012 0.056.
- Local rest matrix rows: `[1.000000, -0.000000, -0.000000, -0.000000]; [0.000000, 1.000000, -0.000000, 0.061583]; [0.000000, 0.000000, 1.000000, -0.000000]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Global rest matrix rows: `[0.985175, -0.107833, 0.133426, -0.355274]; [0.133427, 0.970495, -0.200841, 0.069727]; [-0.107832, 0.215666, 0.970495, 0.169336]; [0.000000, 0.000000, 0.000000, 1.000000]`.
- Local X/Y/Z rest axes in source space: `[0.985175, 0.133427, -0.107832]; [-0.107833, 0.970495, 0.215666]; [0.133426, -0.200840, 0.970495]`.

## Inspection scene and acceptance gate

Open `godot/AnatomicalDiagnosis.tscn` in Godot 4.7.2. Select a joint, choose one local axis, adjust ±10°, or enable a six-second slow oscillation; selecting an opposite-side candidate resets neutral before the switch. 1 front (+Z), 2 side (+X), 3 back (−Z), 4 three-quarter; R restores neutral; hierarchy lines, selected local axes and names overlay the mesh. Test 022/021 versus 027/026, 009 versus 014, 023 versus 028, 001, 005 and 002. These labels are candidates, not confirmed anatomy. The scene manipulates only the original imported instance and never writes assets.

## Repair strategy if visual tests confirm unsuitable skinning

Keep the source immutable and perform any repair on a versioned derived glTF using a Blender-free glTF processing tool. First establish clean, reproducible local-axis/pose examples and identify exact affected surface vertices with painted or numerical weight visualizations. If weights are proven incorrect, edit only affected JOINTS_0/WEIGHTS_0 assignments while respecting four influences and normalized sums; preserve mesh geometry, materials, textures and unchanged skeleton first. If isolated tests instead reveal bad pivots or missing functional joints, design a separate derived skeleton and recompute inverse binds and affected weights consistently; preserve the original and approved Idle and establish compatible retargeting. Verify neutral reconstruction, bind matrices, full deformation, engine import and user-reviewed moving comparison before rebuilding the six clips. Do not alter rest transforms, delete joints, add controls or change skin weights on the basis of this report alone.

No production reconstruction or next milestone should begin until sufficiently verified anatomy and the user’s personal Godot review/approval. Test status is recorded in [execution notes](milestone_01_3_tests.md).
