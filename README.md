# The Big Smoke

[Play in a desktop browser](https://sugnauk.github.io/GTALondon/) · [Windows builds](https://github.com/sugnauk/GTALondon/actions/workflows/london.yml) · [Development checklist](ROADMAP.md) · [Full design](docs/BRIEF.md)

A single-player, third-person London sandbox for Godot **4.8 stable**. This is a playable prototype. The original design describes a much larger commercial game.

## Street-level detail

Open **P → Dealers** to inspect the vehicles or **P → Wardrobe** to try the next appearance option. Use **A / D** to turn a model and **W / S** to zoom. Browsing is free. Enter confirms the highlighted purchase. Workshop shows the current vehicle with fitted upgrades.

| South London | Starter flat |
|---|---|
| ![Driving past Ashdown Court](docs/screens/drive.jpg) | ![Ashdown Court interior](docs/screens/home.jpg) |
| **Dealer preview** | **Wardrobe preview** |
| ![Falcon bodywork](docs/screens/coupe.jpg) | ![Character preview](docs/screens/wardrobe.jpg) |

These screenshots come directly from the WebGL build.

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

[Streets.blend](art/source/Streets.blend) contains the editable street-level models. In Blender use Solid shading with colour set to **Attribute**. The white areas are dyeable. Godot applies paint, skin tone, hair colour and trim at runtime. [London.blend](art/source/London.blend) holds the original props including the clock, phone kiosk and satchel.

The GLBs in art/detail and art/models are checked in. Neither players nor CI need Blender. Rebuild the detailed set with Blender 4.3.2 from the repository root using `blender -b -t 4 -P art/source/detail.py`. This overwrites Streets.blend and its 30 GLBs. Keep hand edits in a separate copy. The original prop generator is art/source/build.py.

The detail kit uses metres. Local +Z faces the street for architecture, and −Z is forward for vehicles and people in Godot. The first UV component selects a channel in art/detail/palette.gdshader. Preserve UVs and the Color vertex attribute during export. Frontages and figures use simplified geometry at distance. Godot supplies the animation pivots, building volumes, upper-storey infill, traffic and interactions. Vehicle classes share body meshes across some catalogue entries.

The London Resource holds vehicle, faction, job, race, property, equipment and business data. Game coordinates the player, city streaming, ambient simulation, activities, streets, law, missions, racing, progression, economy, atmosphere, audio, HUD and saves. The headless suite drives the opening route with live traffic and police, then uses controlled checkpoint positions and encounters for later missions. It does not simulate a complete human playthrough or benchmark performance.
