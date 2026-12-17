# Clean the House! Simulator

A silly Roblox-inspired 3D incremental cleaning game, made with React, Vite and Three.js.

## Run locally

Requires Node.js 18+ (Node 22 recommended).

```sh
npm install
npm run dev
```

Open the URL Vite prints (normally http://localhost:5173). For production: npm run build, then npm run preview.

## How to play

- WASD or arrow keys: move. Q/E or right drag: rotate camera. Scroll: zoom.
- Auto-clean starts enabled. Walk near a mess to clean it. Toggle auto-clean off for manual cleaning with Space or left mouse.
- B opens the upgrade shop. Spend cash on mop power, speed, range, tips and a robot vacuum.
- Finish jobs to unlock larger, harder and more profitable houses. Repeat any unlocked job.
- Touch controls are included. Progress, job state and upgrades save locally in the browser.

All assets are procedural. No accounts, backend, external models or API keys are required.

Run npm test for economy tests.

## Rendering and performance

Auto graphics mode adjusts render resolution from measured frame rate. High quality keeps a higher pixel density and cached directional shadows; Performance lowers resolution and disables the expensive shadow map while retaining soft contact shadows. The HUD displays measured FPS and render draw calls. Static rooms and scenery use merged vertex-colored meshes, messes use GPU instancing, and cleaning particles share a single draw call. Camera and movement use frame-rate-independent damping. The game still uses the original local save format.
