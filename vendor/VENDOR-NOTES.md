# Vendored, pinned build (offline first)

`lib.bundle.js` is a classic-script IIFE bundle built **once** from exact npm versions:

| Package | Exact version | Source |
|---|---|---|
| three | **0.160.0** | `three@0.160.0` (npm tarball, sha512 pinned by npm registry) |
| three addons | **0.160.0** | `examples/jsm/postprocessing/{EffectComposer,RenderPass,UnrealBloomPass,OutputPass,ShaderPass}` |
| mp4-muxer | **5.2.2** | `mp4-muxer@5.2.2` (`Muxer`, `ArrayBufferTarget`, `StreamTarget`) |

Build recipe (reproducible, do not use `@latest`):

```
npm i three@0.160.0 mp4-muxer@5.2.2
esbuild entry-all.js --bundle --format=iife --minify --target=es2020 --outfile=lib.bundle.js
```

`entry-all.js` sets, as globals:

- `THREE` — the whole three namespace (`THREE.REVISION === "160"`)
- `THREE_ADDONS` — `{ EffectComposer, RenderPass, UnrealBloomPass, OutputPass, ShaderPass }`
- `MP4_MUXER` — `{ Muxer, ArrayBufferTarget, StreamTarget }`
- `LIB_INFO` — `{ three: "160", muxer: "5.2.2" }`

Why a classic script and not an ESM importmap: the film must load from a bare `file://`
double-click as well as from a static server, and classic scripts are not blocked by
CORS/module rules. `index.html` loads this file first and then the film's own inline script.

Licenses: `THREE-LICENSE` (MIT, three.js authors) and `MP4MUXER-LICENSE` (MIT, Vanilagy).
