# The Big Smoke • prototype ledger

[32-section design](docs/BRIEF.md) · [Controls and build instructions](README.md)

A tick records a working prototype path. Unticked work includes missing content, fidelity and unverified behaviour. Release decisions require hands-on review. The current build remains single-player, uses fictional assets, and excludes the out-of-scope features in §30.

## 1. Technical foundation • §§1–3, 6–7, 26–27

- [x] Godot 4.8, GDScript, Jolt, browser and Windows exports, third-person orbit and collision, keyboard, mouse and basic gamepad mapping.
- [x] Blender and GLB art pipeline, procedural voxel assembly, streamed blocks, detail distance cutoffs, instancing and pools of reusable local actors and lights.
- [x] Sprint, crouch, vaultable benches, ladders, swimming state, dodge, limb animation, limited ragdoll, driving and collision damage.
- [x] Versioned local progression with checksums, staged writes and backup recovery. Integration test restores a customised vehicle.
- [ ] Profile CPU, GPU, draw calls and memory at 1080p. Establish 60 FPS on representative PCs. Test low-end browser devices. Separate local input authority from simulation for future co-op.
- [x] Add rolling Blender wheels and front steering pivots to the player car, nearby moving traffic, police and race rival. Inspect 20 vehicle configurations in the phone. Test steering, wardrobe migration and mesh channels.
- [x] Add separate animated sleeves and trouser legs, three hairstyles, three jacket cuts, footwear, facial detail and a wardrobe preview.
- [ ] Improve collision for props, furniture and bridges. Add water depth, traversal animations, suspension travel, deformable damage, functional seat switching and fully articulated doors. Validate every vehicle and controller binding.

## 2. London • §§3–4, 20, 25

- [x] Approximately 0.98 km² bounded footprint including the river, seven named zones, terraces, tall buildings, shops, local parks, arches, clock, wheel, bridges, diagonal cuts and a mini-roundabout.
- [x] Red double-deckers, black cabs, left-side traffic loops, signals, pedestrians, shop visits, weather, time, fog, thunder, lamps and wet-weather grip.
- [x] Fit Victorian bays, stucco terraces, balcony estates, warehouses and glazed towers to city blocks. Give homes, shops and garages distinct entrances. Add a detailed furnished flat, sofa and media unit collisions, and simplified distant models.
- [ ] Replace repeated blocks and rectangular road loops with more hand-built irregular streets, authentic junctions, roundabout traffic, full tunnels, estates, terminals and a denser financial district. Expand towards 5–8 km² only after profiling.
- [ ] Improve night emission, surface reflections, geometric LOD transitions, far skyline and interior variety. Replace shared rooms with bespoke spaces and functional furniture.
- [ ] Upgrade local traffic avoidance, blocked lanes, lights per approach, crowd behaviour and pathfinding. Add recorded UK voices and original full-length music. Current sounds are synthesised, radio uses short patterns and speech depends on an installed en-GB voice.

## 3. Crime and freedom • §§5, 8–14, 31–32

- [x] Apartment departure, vehicle theft, rotating value bonuses, resale, legal purchase, gang drop, pursuit, escape, fines, impound, confiscation, prison work, early release and escape sequence.
- [x] Five response levels, last-known-position search behaviour, roadblock and helicopter at high heat. Cleared heat stays cleared. Six independent reputations and local mission rivals.
- [x] Shop theft, fictional packages, fights, optional equipment, health, armour, hospital and short playable prison sentences.
- [ ] Test pursuit difficulty across each district. Improve units stuck behind buildings, road routing, specialised unit tactics, threat reactions, cover, NPC morale, reload animation and prison variety. Add unique faction rewards and territory events.
- [ ] Test the whole introductory route without debug movement on multiple browsers. Tune pay, reputation, acceleration, stopping distance and escape time from playtest feedback.

## 4. Progression • §§15–18, 21–24

- [x] £500 start, five income milestones, 20 vehicle configurations, garage, repairs, optional fuel, 12 modification categories, appearance, boot storage, skills, phone and clickable map.
- [x] Ten property listings and eleven businesses, rental cycles, stock, employees, expansion, vehicle assignment and supply runs. Work, contacts, equipment, messages, local records and statistics on phone.
- [ ] Add skill effects beyond current limited bonuses. Tune legal and criminal progression in long sessions. Extend vehicle storage, handover animations, employee selection, property benefits, banking and business consequences.
- [ ] Expand mission-specific actions. Several occupations and crimes share pickup, hold and handover mechanics. Improve recovery, repair, escort, investigation, pursuit and armoured transport sequences. Build ten authored narrative contracts with dialogue and branching complications.

## 5–6. Expansion • §§19–23, 28–29

- [x] 23 configured contract routes and six rotating offers. Eight race formats with checkpoint timing, ghost competition on selected events, drift scoring, class restrictions, local records and a plate reward.
- [x] Temporary incidents include road closures, collisions, NPC chases, cargo, crowds, weather and rare vehicles. Activity is optional.
- [ ] Deepen incidents and faction disputes. Add full championship seasons, several AI competitors, advanced race rewards, route preview and street-to-circuit transitions. Add multi-stage heists and distinct endgame assets.
- [x] Build 11 Blender body meshes, a separate five-spoke wheel, vehicle-specific lights, vents, wing mirrors, roof details and dynamic paint.
- [ ] Give variants within each class unique silhouettes and add cockpit detail before expanding toward 60 vehicles. Review density against the three-district, 1–2 km² initial commercial target.

## 7. Release • §§2, 24–32

- [x] Actions imports, tests, builds Windows and deploys the single-threaded Web export to Pages.
- [ ] Cross-browser save persistence, migration, recovery from interrupted writes, economy abuse testing, manual Windows testing, audio mix, control remapping, accessibility, controller parity, long-session soak tests, Steam integration, signing and distribution.
- [ ] No commercial release claim until these gates are met. Keep full destruction, multiplayer servers, licensed brands and mobile ports outside this prototype.
