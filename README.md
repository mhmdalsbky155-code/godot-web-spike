Static Godot 4.3 web build (Compatibility renderer, threads enabled).

GitHub Pages cannot send COOP/COEP headers, so `coi-serviceworker.js` installs a service
worker that adds them and reloads the page once; without it the threaded build refuses to
start. Source project: the `main` branch.
