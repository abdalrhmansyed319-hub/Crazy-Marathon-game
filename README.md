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
| `vendor/lib.bundle.js` | pinned build of `three@0.160.0` + addons + `mp4-muxer@5.2.2` |
| `vendor/VENDOR-NOTES.md` | exact versions + reproducible build recipe |
| `vendor/*-LICENSE` | MIT licenses |

## Status

| Stage | Scope | State |
|---|---|---|
| 0 | plan: 127 shots / 9000 frames / 300.00 s | delivered, confirmed |
| **1** | Shades model + 16×16 face + **Hero Frame gate** | **delivered — awaiting your confirmation** |
| 2 | supporting cast animation library | next |
| 3 | Voice Lab (Gemini TTS, key in sessionStorage only) | |
| 4 | sound engine + test panel | |
| 5.1–5.8 | one sequence per stage, with picture+subtitle+sound | |
| 6 | full timeline + MP4 export | |
