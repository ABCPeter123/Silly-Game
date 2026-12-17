# Clean the House! Simulator

The native Roblox game lives in [`roblox/`](roblox/README.md). Open that folder in VS Code and use Rojo to sync with Roblox Studio. The instructions below cover the browser version.

A Roblox-inspired 3D incremental cleaning simulator. React + Vite + Three.js, procedural assets and original Web Audio effects.

## Start
```sh
npm install
npm run dev
```
Open the URL Vite prints. Run `npm test` and `npm run build` for checks.

## Play
WASD / arrows move, Q/E or right drag rotates, scroll zooms, Space cleans when auto-clean is off, B opens upgrades. Touch controls are included. Complete each job to advance to the next level. There is no final stage or upgrade-level cap; ten themed layouts rotate with deterministic variations, increasing difficulty, payouts and room sizes. Object counts and movement/range asymptotically stabilize to preserve playability.

Passive cash accrues at $0.25/s + $0.18/s per completed job + $1.10/s × business level^1.45. The same rate applies online and offline, with no elapsed-time cap. The browser stores the last settlement timestamp and fractional earnings, and settles before changing income rates. Local storage is not a secure server economy; use one active tab and the same browser profile. Clearing storage deletes progress. Legacy saves keep cash, jobs, cleaned count and upgrades, and start the new campaign at jobs + 1 with a fresh layout.

Graphics: Auto adapts resolution based on FPS; High quality keeps cached shadows; Performance lowers resolution and uses soft contact shadows. Static geometry and dirt are batched. Audio is synthesized locally and activates on interaction; toggle it in the HUD.
