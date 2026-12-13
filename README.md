# Crazy Marathon — a 5:00 voxel action-comedy short

Self-contained browser film: one `index.html`, canvas 16:9 at 30 fps, subtitles only, no music.

## Run

```
python3 -m http.server 8000
# then open http://localhost:8000/
```

`index.html` also works from `file://` because the only dependency is loaded as a classic
script from `vendor/lib.bundle.js` (no importmap, no CDN, no network).

## Assets

| Path | What it is |
|---|---|
| `index.html` | the whole film: config, textures, characters, world, shots, audio, player |
| `vendor/lib.bundle.eea70b3c6c.js` | pinned build of `three@0.160.0` + addons + `mp4-muxer@5.2.2` (content-hashed name: a stale cached bundle was pairing with a new index.html and killing the boot) |
| `vendor/lib.bundle.js` | legacy filename, kept only as a runtime fallback |
| `vendor/VENDOR-NOTES.md` | exact versions + reproducible build recipe |
| `vendor/*-LICENSE` | MIT licenses |

## What the quality pass changed

- **Face**: the hero's face is no longer a painted decal. It is a real 3D relief
  layer (brow wedges, inset lenses with highlights, nose bridge, teeth plate with
  divider grooves, lower lip) built over a clean skin base, so it stays readable
  while the head turns. The canonical 16×16 grid is still there and is what the
  `GRID` toggle shows (grid invariant re-verified: 0 / 256 mismatched cells).
- **Geometry**: bodies, heads, gloves, boots, caps, muzzles use rounded boxes
  instead of hard cubes.
- **Materials**: gloss / satin / matte / plastic / lens presets, per-part
  roughness + metalness, environment reflections.
- **Lighting & post**: ACES filmic exposure, soft shadow maps, three-point rig,
  PMREM environment, bloom + vignette + SMAA (5-pass composer).

## Status

| Stage | Scope | State |
|---|---|---|
| 0 | plan: 127 shots / 9000 frames / 300.00 s | delivered, confirmed |
| **1** | Shades model + 16×16 face + **Hero Frame gate** | **delivered (quality pass 2) — awaiting your confirmation** |
| 2 | supporting cast animation library | next |
| 3 | Voice Lab (Gemini TTS, key in sessionStorage only) | |
| 4 | sound engine + test panel | |
| 5.1–5.8 | one sequence per stage, with picture+subtitle+sound | |
| 6 | full timeline + MP4 export | |
