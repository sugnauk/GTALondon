# The Big Smoke

[Play in a desktop browser](https://sugnauk.github.io/GTALondon/) · [Windows builds](https://github.com/sugnauk/GTALondon/actions/workflows/london.yml) · [Development checklist](ROADMAP.md) · [Full design](docs/BRIEF.md)

A single-player, third-person London sandbox for Godot **4.8 stable**. This is a playable prototype. The original design describes a much larger commercial game.

## First ten minutes

1. Press **E** in the bedsit. **F** takes the parked Midge a few steps ahead. Move towards it if the prompt changes. Use **WASD** and **Space** for the handbrake. The first street runs east towards Salvage.
2. Break contact with the police and wait for the search counter to clear. Keep the car. Stop within 14 metres of the gold Salvage marker and press **E** before exiting. Price varies with damage and the rotating buyer request.
3. Press **P**, select **Contracts**, then **Violet • gang drop** and accept. Follow the marker towards Brixton. Pick a vehicle before collecting if you want a quicker getaway. Press **E** at the pickup. Head for Garage on the next street north. If you're followed, keep going and return after the search ends. Press **E** to hand over.
4. In **P → Dealers** buy a £2,500 Midge. If already driving or indoors, get out and use **Garage** on the phone to call it. Use **U** inside your car. A no-crime start is available through Red letter and the cab shift.
5. To try prison, surrender with **X** during a pursuit of two stars or higher. Use **E** near laundry and yard alternately to cut time. Visit Contact, then Yard and Canteen for the optional escape. Serving time clears heat. Escaping begins a fresh temporary pursuit.

## Controls

| Input | Action |
|---|---|
| Click, move mouse / arrows | Capture and orbit the camera / keyboard camera |
| Esc | Release pointer or go back |
| WASD, Shift, Space, C | Move, sprint, jump or vault low benches, crouch |
| E / F | Interact with markers, doors or yellow ladders / enter or leave vehicles |
| W / S, A / D, Space | Drive or brake and reverse, steer, handbrake |
| H / L / R / U | Horn, headlights, radio, workshop |
| P, M | Phone, full map. Click the map to pin a point |
| Up / Down, Enter, Left | Browse, select and return. The phone also accepts mouse clicks and wheel scrolling |
| Q or captured click, B, V | Attack, block, dodge |
| Right mouse, R on foot | Aim, reload when equipped |
| G near eligible shop / X | Take the till / surrender |
| T | Return home between jobs when clear of police |
| F3 in debug builds | Test the wanted system, weather, NPCs, block streaming, economy and a contract |

Gamepad basics use left and right sticks, south to jump or confirm, west to interact, north for vehicles, Back for phone and D-pad navigation. Keyboard and mouse are recommended. The phone pauses simulation. A job marker takes precedence over custom pins.

## Saving

Phone → Save writes local progress. Autosaves occur at intervals and on major transactions. The game keeps a previous checksummed copy. Browser storage is origin and profile specific. Clearing site data can erase it. PC and browser saves are separate. Vehicles return via Garage. Active contracts, transient NPCs and active searches are session-only. Sentences persist. The local save is not tamper-proof.

## Build

Open project.godot in Godot 4.8 stable, or run from the repository root with templates installed.

```sh
godot --headless --import
godot --headless --script res://tests.gd
mkdir -p build/web build/windows
godot --headless --export-release Web build/web/index.html
godot --headless --export-release Windows build/windows/BigSmoke.exe
python3 -m http.server 8000 --directory build/web
```

Open http://localhost:8000. The single-threaded Compatibility export uses WebGL 2. The Windows export is a standalone x86-64 executable. On GitHub open a successful London run and download BigSmoke-Windows under Artifacts. Extract before launching. The Windows package is unsigned.

## Art and systems

[London.blend](art/source/London.blend) is the editable Blender scene. The GLBs in art/models are checked in, so neither players nor CI need Blender. To regenerate from the procedural source, run `blender -b -t 4 -P art/source/build.py` with Blender 4.3.2. That rebuild overwrites the scene and GLBs. Keep hand edits in a separate copy. The shell meshes use vertex colours and accept dealership paint. Godot assembles them with animated components and generates the remaining city kit with instanced boxes.

The London Resource holds vehicle, faction, job, race, property, equipment and business data. Game coordinates the player, city streaming, ambient simulation, activities, streets, law, missions, racing, progression, economy, atmosphere, audio, HUD and saves. The headless suite drives the opening route with live traffic and police, then uses controlled checkpoint positions and encounters for later missions. It does not simulate a complete human playthrough or benchmark performance.
