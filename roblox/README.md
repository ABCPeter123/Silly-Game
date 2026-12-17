# Clean the House! Roblox edition

Native Luau port. The React edition remains unchanged.

## Quick start

1. Download [CleanTheHouse.rbxlx](./CleanTheHouse.rbxlx) using GitHub's download raw file control.
2. Open it in Roblox Studio with File > Open from File, then press Play.
3. Alternative: open a new Baseplate, open View > Command Bar in edit mode, paste the entire contents of [Install.lua](./Install.lua), and press Enter. Press Play. The installer replaces only the three named Clean* folders.
4. Publish via File > Publish to Roblox. Studio uses temporary saves by default so unpublished places run immediately. To test persistence inside Studio, publish a test place, enable Studio Access to API Services in Security, and set the boolean attribute CleanUseDataStore on ServerStorage to true. Prefer a separate test experience since Studio can access production DataStores.

## Rojo development

From this directory run `rojo serve` and connect the Studio Rojo plugin, or build with `rojo build -o CleanTheHouse.rbxlx`.

## Gameplay

WASD or mobile thumbstick, mouse camera. Auto-clean starts on. Turn it off and hold E or CLEAN for manual cleaning. B opens upgrades. Ten distinct themes rotate with procedural mirrored/jittered layouts, expanding rooms, harder dirt and higher payouts. Complete each room to advance without a final level. The cleaning company earns money continuously online and offline. Robot vacuum, tips, power, speed and radius are upgradeable.

Each player has a separate room in a shared server. The server owns economy calculations, selects targets from server-observed character positions, validates purchases and advances levels. DataStore UpdateAsync saves every 40 seconds and on leave, with a session lease. Failed live loads kick rather than overwriting data; Studio without API access uses temporary progress. Sound uses a bundled Roblox sound asset.

Web progress is separate. This port needs Roblox Studio playtesting, live DataStore testing, device performance testing and sound verification before public release. Suggested initial server size: 8–12 players. Consider enabling Workspace.StreamingEnabled to reduce client rendering overhead. Client-replicated movement has not undergone comprehensive anti-exploit testing.

## Startup troubleshooting
The place includes a static furnished preview and a permanent spawn platform. Press F5 to generate the actual room. Startup errors are displayed in the HUD. F9 opens the Developer Console during Play; the Studio Output panel is also available from the View tab or Window menu, depending on Studio version. If the place import fails, paste the complete Install.lua into the edit-mode Command Bar.

## Skyscraper update
- Every floor is 18 studs higher than the previous floor in a tower sector. Finish cleaning and use the elevator (F or HUD). Six completed floors remain as lightweight architectural shells; the current floor has full detail. At every 256th floor the tower re-bases its physical coordinates to avoid engine precision loss, but the saved floor number, difficulty, income and displayed altitude continue increasing. Older rooms are not individually walkable.
- Gold dirt pays 4x, purple stains are tougher and pay 1.5x. Half-floor contracts and every fifth floor milestone add deterministic rewards. Clean messes to charge Q / Power Sweep, which cleans nearby targets. Upgrades remain uncapped. Passive income uses server wall time and is independent of session duration.
- Native avatar controls, improved responsive HUD, city skyline, glazed railings, floor trims, and a floor leaderboard. No paid purchases are configured. No user-supplied asset IDs are needed.

## Tower visuals and performance v2
- 22-stud floor spacing, open cutaway railings, ten floor palettes, larger skyline, roads and recognizable archived interiors.
- The nearest three completed floors retain full deterministic furnishings, the next seven use cheap silhouettes. Archive rooms are visual only. Cached archive models are reused until their detail tier changes; at sector boundaries physical height rebases as before.
- V / Tower View opens a wide camera view. A/D or arrow keys orbit it. V returns to the normal camera. The camera is designed to view, not enter, old rooms.
- Graphics HIGH/FAST toggles local shadows and bloom; the HUD measures actual client FPS. Streaming target radius is 384 studs. Temporary cleaning particles and reward billboards are local; each client limits concurrent bursts to eight. No per-dirt Highlight or PointLight instances. Dirt mesh updates are quantized and room snapshots are throttled. Current save format and deterministic dirt locations are preserved.
- Native device performance and visual quality still require Roblox Studio testing.

Overview temporarily disables avatar movement, and the tower core uses segmented supports reaching the city ground.

## Compact tower, boss and equipment update
Floor spacing is now 13 studs. Completed floors retain the existing archive detail tiers. Auto graphics mode reduces shadow and bloom cost if frame rate stays below 43 FPS; choose HIGH or FAST manually using the graphics button. The default is AUTO. Each floor has a deterministic contract modifier, and every fifth floor ends in a boss encounter after cleaning the regular messes. Stand near the boss and clean to deal damage, use Q for a charged strike and move out of the marked attack area. Boss HP and defeated boss counts persist. Defeating a boss grants 3 additional salvage; every completed floor grants 1 salvage. R opens the equipment workshop. Salvage can be earned only through gameplay, never bought with Robux, and cannot be traded. Recycle 3 salvage for Foam (50%), Vortex (30%), Plasma (15%), Solar (4%) or Nova (1%). Alternatively craft any specific item for its displayed salvage price. Duplicates increase that weapon's power by 12% of base power each. Equipment changes cleaning and boss power. Old saves migrate automatically.

### Optional cosmetic monetization
Create two game passes under Creator Hub > Monetization > Passes for this experience, suggested prices 19 Robux for Golden equipment and 29 Robux for Rainbow trail. In Roblox Studio, select ServerStorage and add numeric attributes GoldMopPassId and RainbowTrailPassId with the corresponding real pass IDs. Publish to the existing experience. The shop queries Roblox for availability and the price, and the server checks ownership before granting cosmetics. Until configured, the shop stays hidden. No paid currency, paid random rewards, paid combat power or paid salvage. Test in a published private experience before enabling purchases.

Boss variants have different attack radii, wind-up durations and cooldowns. Auto graphics selects Fast for the rest of the session after sustained low FPS; switch back to Auto or High to retest shadows.

## Architectural art pass
Realistic lighting is saved in the place and Rojo config (Studio-only property). Warm afternoon key light, cool ambient, controlled exposure, environment specular/diffuse, color grading and atmosphere. Ten material palettes, open picture windows, fabric upholstery, wood and marble furniture, decorative trim, planted plazas and an urban skyline. Local lights are limited to two non-shadow-casting fixtures per active room. Built-in materials need no asset upload. This is still procedural primitive art, not an imported custom mesh asset pack. Gameplay seed and save schema are unchanged. Research references: https://create.roblox.com/docs/environment/lighting ; https://create.roblox.com/docs/performance-optimization/improve ; https://create.roblox.com/docs/parts/materials .

Optional rounded furniture uses one shared, generated 300-triangle mesh on the client and at most 36 clones on the active floor. The original parts retain server collision; the visuals are replaced locally only when generation succeeds. FAST mode restores primitives. Published experiences may need Allow Mesh / Image APIs enabled in Security, subject to Roblox eligibility. No permission changes are made automatically. If unavailable, the built-in material art pass still works. UIStroke now uses Border mode on buttons, fixing outlined text. Use Shift+F2 in the Roblox client to inspect render stats and Ctrl+Alt+F6 in Studio for MicroProfiler (shortcuts may vary).

Fast mode also hides marked decorative details on the client without changing collision, floor layout or gameplay. The set is maintained from streaming events, not a per-frame workspace scan.

## Showroom and boss update

Use the newest place or reinstall in edit mode. Existing floors and purchases remain in the same DataStore. The cosmetic shop stays hidden while no passes are available.

- Pick one of two free boosts per floor. Jet adds 35% cleaning power, Mint adds 45% mess cash, Surge doubles charge from cleaning and sustained attacks, Wide increases reach by four studs, and Spark gives each cleaning hit a 20% chance of triple power. The choice persists until the elevator ride. The pair is fixed for that floor.
- From floor 3 onward, orange-banded armored messes appear among ordinary messes. They take 56% damage and pay 1.8x. Their chance rises by 1.8 percentage points per floor up to 52%. The salvage workshop still offers both direct crafting and recycling with visible odds.
- Every fifth floor ends with a boss. Watch the red area. Leave the circle, sidestep a beam, or move diagonally out of a cross. Dodging gives 40 charge and 1.8 seconds of increased basic damage. Getting hit interrupts attacks for 1.05 seconds. Rage starts at half health. Basic damage per second and sweep damage have separate ceilings.
- Your first boss unlocks Bubble Buddy. Each boss increases permanent power using the saved win count. The multiplier is 1 + 0.08 times the square root of wins.
- Ten lighting and color palettes, destination signs, animated bosses, weapon beams and a local companion. Fast mode drops the extra room decorations. Sound switches between music with effects, effects only and mute. Three exploration motifs and a faster boss sequence use pitched bundled sounds. No external audio IDs are needed.

### Studio playtest

In edit mode, run this in the Command Bar with temporary Studio saves enabled (the default).

```lua
local storage = game:GetService("ServerStorage")
storage:SetAttribute("CleanPreviewFloor", 5)
storage:SetAttribute("CleanPreviewBoss", true)
```

Press Play. Check warning geometry, dodge charge, sweep, the first companion unlock and the next elevator. Try 10, 15, 20 and 25 for other bosses. Set CleanPreviewBoss to false to test a full floor. Remove both attributes to reset. Preview grants temporary upgrades, cash and salvage only in Studio sessions using temporary data. Check phone layouts, frame time and sound on actual devices before publishing.
