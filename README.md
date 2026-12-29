# Godot 4.3 web export spike

A minimal Godot 4.3 3D project used to prove that a Godot project can be exported for the
web and run from GitHub Pages on a phone, and to judge whether the renderer is a real step
up from a hand-written Three.js scene.

What the scene contains:
- a short corridor built from `QuadMesh`/`BoxMesh`/`CylinderMesh` in code,
- PBR materials with colour, normal and packed ORM maps (CC0 textures from ambientCG,
  downscaled to 512 px; the ORM map is packed here from the separate AO/roughness/metalness
  maps as R=AO, G=roughness, B=metalness),
- one shadow-casting `SpotLight3D` used as a torch, three dim ceiling lamps, a dim coloured
  ambient light, depth fog, ACES tonemapping and glow.

Renderer: **Compatibility** (OpenGL ES 3 / WebGL 2). That is the only renderer Godot 4.3
can export to the web; Forward+/Mobile (Vulkan) builds are not available for web.

Web export settings: thread support enabled, so the build requires cross-origin isolation.
GitHub Pages cannot send COOP/COEP headers, so the exported page loads
coi-serviceworker (MIT) which installs a service worker that re-serves the page with
`Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy: require-corp`,
then reloads once.

Build:

```sh
godot --headless --path . --import
godot --headless --path . --export-release "Web" build/web/index.html
```

The exported build is served from the `gh-pages` branch:
https://mhmdalsbky155-code.github.io/godot-web-spike/
