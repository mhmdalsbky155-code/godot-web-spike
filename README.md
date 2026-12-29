# Godot 4.3 web export spike

Static build of a Godot 4.3 project exported for the web, served from GitHub Pages.

- Renderer: Compatibility (OpenGL ES 3 / WebGL 2)
- Threads: enabled, so the build needs cross-origin isolation; `coi-serviceworker.js`
  adds the COOP/COEP headers that GitHub Pages cannot send.
- Scene: a short corridor with PBR materials (colour + normal + packed ORM maps from
  ambientCG, CC0), one shadow-casting spot light, dim ambient light, depth fog and glow.

Source project lives on the `main` branch; this branch holds only the exported build.
