# THE BIG SMOKE — Full Game Development Prompt

## 1. Project Overview

Build a fully playable, third-person, open-world crime sandbox set in a condensed, fictionalised version of modern London.

The game should combine:
- GTA's open-world freedom, driving, criminal activities and progression.
- Teardown's detailed voxel aesthetic.
- Shadows of Doubt's atmospheric urban environments.
- Star Citizen's criminal contracts, prison gameplay and economic progression.

The player begins as an ordinary London resident with minimal wealth and gradually develops their own criminal, commercial or legitimate career.

The game must prioritise freedom, replayability, satisfying driving, emergent gameplay and meaningful progression.

**Working title:** The Big Smoke.

## 2. Technical Requirements

- Engine: Godot 4.
- Language: GDScript.
- Physics: Jolt Physics.
- Platform: PC, targeting Steam distribution.
- Perspective: Third person.
- Graphics: High-detail 3D voxel-style models.
- Single-player initially, with modular architecture that does not unnecessarily prohibit future cooperative multiplayer.
- Keyboard, mouse and controller support.
- Persistent local save system.
- Modular, data-driven architecture.
- Target 60 FPS at 1080p on mid-range gaming hardware.

Use optimised voxel-style meshes rather than individual voxel objects wherever possible.

Implement chunk-based world streaming, mesh instancing, object pooling, level-of-detail systems, simplified collision geometry and distance-based simulation.

Do not require full voxel destruction.

## 3. Art Direction

Create a mature, atmospheric voxel aesthetic. Avoid making the game look like Minecraft or a simplistic Roblox experience.

The visual identity should feature:
- Detailed British architecture.
- Realistically proportioned voxel vehicles and characters.
- Terraced houses, council estates and commercial buildings.
- British road markings and street furniture.
- Red double-decker buses and black cabs.
- Dynamic rain, fog, thunderstorms and sunshine.
- Wet roads and reflections.
- Neon lighting and illuminated shopfronts.
- Functional traffic lights and streetlights.
- Detailed, accessible interiors.
- Animated characters and vehicles.
- Visible vehicle damage.
- Atmospheric day and night lighting.

Maintain a consistent voxel resolution, colour palette and visual style throughout all assets.

Use fictional brands inspired by recognisable British and international products.

## 4. Open World

Build a compressed version of London that captures its architectural diversity, atmosphere and recognisable geography without requiring a geographically accurate recreation.

The eventual map should contain approximately 5–8 km² of dense, explorable urban environments.

### Districts

**South London**
- Starting district.
- Affordable flats.
- Council estates and terraced housing.
- Local shops.
- Entry-level gang contracts.
- Affordable vehicle dealerships.

**Central London**
- Recognisable landmarks.
- Commercial streets.
- Banks and jewellery shops.
- Hotels and restaurants.
- High-value criminal opportunities.

**West London**
- Luxury residential neighbourhoods.
- Expensive properties.
- Premium vehicle dealerships.
- Wealthy NPCs.
- High-end commercial opportunities.

**North London**
- Residential suburbs.
- Parks.
- Local businesses.
- Garages and commercial properties.

**East London**
- Nightclubs.
- Markets.
- Warehouses.
- Street racing.
- Gang activity.

**Canary Wharf**
- Financial district.
- Skyscrapers.
- Luxury apartments.
- Corporate contracts.
- Endgame missions.

**Docklands**
- Shipping terminals.
- Warehouses.
- Industrial facilities.
- Cargo transport.
- Contraband contracts.

Include the River Thames, bridges, railway arches, parks, alleys, tunnels, car parks and recognisable London-inspired landmarks.

Use a hybrid approach where important roads and landmarks are manually designed, while surrounding buildings are assembled from modular assets.

Do not generate a repetitive American-style grid city. London should contain irregular roads, narrow streets, roundabouts, historical architecture and varied building layouts.

## 5. Core Gameplay Loop

The player should be able to:

1. Explore London freely.
2. Discover jobs, contacts and opportunities.
3. Accept legal or criminal contracts.
4. Complete objectives.
5. Deal with police, rivals or other complications.
6. Receive payment.
7. Purchase vehicles, equipment, properties and businesses.
8. Unlock more lucrative opportunities.
9. Repeat at progressively higher levels of wealth and influence.

Players must be able to ignore missions entirely and simply explore, drive, shop, customise vehicles or participate in recreational activities.

Do not impose mandatory career paths or a compulsory linear campaign.

## 6. Character Controller

Implement:
- Walking.
- Sprinting.
- Jumping.
- Crouching.
- Vaulting.
- Ladder climbing.
- Swimming.
- Melee combat.
- Third-person aiming.
- Object interactions.
- Entering and exiting vehicles.
- Contextual animations.
- Ragdoll physics.
- Smooth third-person camera movement.
- Camera collision avoidance.

Movement should feel responsive, polished and natural.

Include character customisation covering clothing, footwear, hairstyles, accessories, jewellery and appearance.

Introduce skills that develop through gameplay, including driving, stamina, strength, shooting, stealth and negotiation.

Avoid excessive RPG stat inflation.

## 7. Vehicle System

Driving is a primary gameplay pillar and must receive substantial development attention.

Implement a custom arcade vehicle controller with convincing vehicle weight and responsive handling.

### Vehicle mechanics

- Acceleration and braking.
- Suspension.
- Weight transfer.
- Handbrake turns.
- Drifting.
- Variable traction.
- Vehicle-specific handling.
- Collision damage.
- Functional doors.
- Headlights, brake lights and indicators.
- Horns.
- Engine sounds.
- Vehicle radios.
- Entering and exiting vehicles.
- Passenger seats.
- Boot storage.
- Optional fuel consumption.
- Vehicle recovery.
- Repair and servicing.

All traffic must follow British left-hand driving rules.

### Vehicle categories

Eventually implement approximately 60 vehicles across:
- Hatchbacks.
- Saloons.
- SUVs.
- Sports cars.
- Supercars.
- Classic cars.
- Motorcycles.
- Vans.
- Lorries.
- Taxis.
- Buses.
- Police vehicles.
- Emergency vehicles.

Each vehicle should possess distinct characteristics, pricing, handling, acceleration and top speed.

### Vehicle ownership

Players can purchase, sell, store, repair and customise vehicles.

Owned vehicles should persist between sessions and be accessible through garages, properties and vehicle recovery services.

### Vehicle customisation

Include:
- Paint colours.
- Wheels.
- Body kits.
- Suspension.
- Engine upgrades.
- Transmission upgrades.
- Brakes.
- Tyres.
- Exhausts.
- Window tint.
- Number plates.
- Interior customisation.

Upgrades must visibly or mechanically affect the vehicle.

## 8. Vehicle Theft and Resale

Vehicle theft must be a fully developed standalone gameplay mechanic.

Players can steal NPC vehicles, parked vehicles and vehicles associated with specific contracts through fictional, game-specific interactions.

Stolen vehicles should have varying resale values depending on:
- Vehicle category.
- Condition.
- Rarity.
- Demand.
- Current contracts.
- Criminal reputation.

Introduce underground vehicle dealers and salvage businesses that purchase stolen vehicles.

Players can:
- Steal vehicles for personal transportation.
- Sell stolen vehicles to underground dealers.
- Complete specific vehicle acquisition contracts.
- Acquire rare or valuable vehicles.
- Collect vehicles.
- Recover abandoned vehicles.
- Purchase salvage businesses.
- Complete vehicle-related gang missions.

Introduce a rotating list of requested vehicles with bonus payments.

Higher-value vehicle contracts should carry greater in-game risks and potentially trigger stronger police responses.

Use abstract game mechanics rather than realistic vehicle theft or resale procedures.

Vehicle theft should remain viable throughout the game, from acquiring ordinary hatchbacks to completing high-value collection contracts.

## 9. Criminal Activities

Develop multiple interconnected criminal gameplay loops.

Include:
- Vehicle theft and resale.
- Shop robberies.
- Contraband deliveries.
- Drug dealing contracts.
- Drug collection and drop-off missions.
- Gang courier missions.
- Cargo retrieval.
- Illegal street racing.
- Gang-related combat.
- Stolen goods contracts.
- Warehouse missions.
- Jewellery heists.
- Bank heists.
- Armoured transport missions.
- Prison escape missions.
- High-value organised crime contracts.

Criminal activities should vary in difficulty, payout, reputation requirements and probability of police intervention.

Use fictional items, abstract interactions and game-specific mission mechanics.

Players should also be able to commit opportunistic crimes without accepting a formal contract.

## 10. Gangs and Factions

Introduce multiple fictional gangs and organisations throughout London.

Each faction should have its own:
- Territory.
- Leadership.
- Visual identity.
- Vehicles.
- Criminal specialities.
- Reputation system.
- Mission pool.
- Rivalries.
- Rewards.
- Progression tiers.

### Example factions

**The Borough Syndicate**
- Street-level criminal contracts.
- Drug drop-offs.
- Vehicle theft.
- Local gang disputes.

**Docklands Collective**
- Cargo transportation.
- Contraband contracts.
- Warehouse activities.

**Underground Motor Club**
- Vehicle acquisition.
- Underground racing.
- Rare vehicle contracts.

**The Night Network**
- Nightclubs.
- Nightlife-related contracts.
- Commercial opportunities.

**The Consortium**
- High-value criminal contracts.
- Corporate missions.
- Luxury assets.

**Independent Contractors**
- Freelance jobs.
- Mercenary contracts.
- Miscellaneous opportunities.

Players should not be forced to join a gang permanently.

Allow players to work with different factions, develop relationships and unlock progressively more valuable contracts.

Faction hostility should remain localised and activity-dependent. Do not make the entire city permanently hostile because of faction decisions.

## 11. Drug-Related Gang Contracts

Drug dealing should primarily function as a gang contract system.

Example contract categories:
- Collect a fictional package.
- Deliver packages to designated NPCs.
- Complete multiple drop-offs.
- Transport fictional contraband between districts.
- Retrieve missing cargo.
- Protect a gang shipment.
- Recover a package during a rival encounter.
- Complete higher-value delivery contracts.

Use fictional substances and abstract package-based mechanics.

Contracts should vary through:
- Delivery location.
- Number of objectives.
- Time constraints.
- Package value.
- Rival interference.
- Police response.
- Vehicle requirements.
- Reputation rewards.

Introduce higher-paying contracts as the player's gang reputation increases.

The emphasis should be on driving, exploration, risk management and dynamic encounters, rather than simulating real-world drug manufacturing or distribution procedures.

## 12. Police and Wanted System

Implement a temporary GTA-inspired wanted system.

**Do not implement a persistent criminal record that causes police to continuously pursue the player after a successful escape.**

The player must be able to return to normal gameplay after resolving a wanted event.

### Wanted levels

**One star**
- Nearby officers investigate.
- Limited local pursuit.

**Two stars**
- Police vehicles actively pursue the player.

**Three stars**
- Increased police response.
- Additional pursuit vehicles.

**Four stars**
- Specialist units.
- Roadblocks.
- More aggressive pursuit behaviour.

**Five stars**
- Maximum police response.
- Armed response units.
- Helicopter surveillance.
- Large-scale pursuit events.

### Police behaviour

Implement:
- Routine police patrols.
- Witness reporting.
- Crime detection.
- Police vehicle pursuits.
- On-foot pursuits.
- Search states.
- Escalating responses.
- Arrests.
- Surrender.
- Vehicle impoundment.
- Confiscation of relevant illegal inventory.

Police should operate using simulated knowledge of the player's location.

If police lose sight of the player, transition into a search state.

After a successful escape and an appropriate cooldown:
- Remove all wanted stars.
- End active police searches.
- Restore normal police behaviour.
- Allow unrestricted exploration.
- Do not automatically restart previous pursuits.

### Persistent progression

Criminal reputation with gangs should persist.

The game may track historical arrests, crimes and completed pursuits for statistics and achievements, but these records must not generate permanent police hostility.

Normal exploration should remain enjoyable regardless of how extensively the player has participated in criminal activities.

## 13. Prison Gameplay

When arrested, the player may receive a fine, have relevant items confiscated or be transported to prison depending on their wanted level.

Prison must be a playable location inspired by Star Citizen.

Include:
- Cells.
- Communal areas.
- Cafeteria.
- Exercise yard.
- Prison employment.
- Inmate NPCs.
- Criminal contacts.
- Prison-specific contracts.
- Optional fictional escape missions.

Players can:
- Serve a short sentence.
- Complete work to reduce their sentence.
- Pay applicable fines.
- Participate in prison activities.
- Attempt an escape through designed gameplay sequences.

Avoid excessively long sentences or compulsory waiting.

A successfully completed prison sentence should completely clear the active wanted level.

Escaping prison can initiate a new wanted event, but successfully resolving that event must eventually return the player to normal unrestricted gameplay.

Prison should create additional entertainment rather than act solely as punishment.

## 14. Combat

Combat should feel consequential and relatively grounded.

Implement:
- Unarmed combat.
- Blocking.
- Dodging.
- Melee weapons.
- Third-person aiming.
- Firearms.
- Reload animations.
- Recoil.
- Ammunition.
- Cover.
- Armour.
- NPC morale.
- Non-lethal interactions.

Firearms should be less common and more expensive than in American crime games, reflecting the distinctive British setting.

Avoid making gunfights the solution to every mission.

Player death should result in hospital recovery and a reasonable financial penalty rather than loss of permanent progression.

## 15. Legitimate Employment

Allow players to earn money legally.

Include:
- Taxi driving.
- Bus driving.
- Parcel deliveries.
- Commercial cargo transportation.
- Vehicle recovery.
- Mechanic jobs.
- Chauffeur services.
- Security contracts.
- Organised racing.
- Business management.

Jobs should provide reliable income and varied gameplay.

Legal activities should remain economically viable throughout the game.

## 16. Economy and Wealth Progression

Implement a persistent economy using British pounds.

Suggested starting balance: £500.

Illustrative asset prices:
- Used hatchback: £2,500.
- Starter flat: £25,000.
- Sports car: £65,000.
- Small business: £150,000.
- Luxury apartment: £500,000.
- Supercar: £1,500,000.
- Major commercial property: £5,000,000.

Treat these as initial balancing values rather than fixed prices.

Income sources include:
- Legal employment.
- Criminal contracts.
- Vehicle resale.
- Racing.
- Business profits.
- Rental income.
- Cargo transportation.
- Faction rewards.
- Heists.

Expenditure includes:
- Vehicles.
- Properties.
- Businesses.
- Equipment.
- Clothing.
- Repairs.
- Medical treatment.
- Fines.
- Employees.
- Upgrades.

Balance the economy to provide regular achievable milestones alongside expensive long-term objectives.

Avoid excessive grinding.

## 17. Property Ownership

Players should be able to purchase:
- Starter flats.
- Houses.
- Luxury apartments.
- Penthouses.
- Mansions.
- Garages.
- Warehouses.
- Commercial properties.

Properties should provide functional benefits, including:
- Safe locations.
- Inventory storage.
- Vehicle storage.
- Customisation.
- Mission planning.
- Business operations.
- Rental income.

Implement enterable interiors for important properties.

Players should be able to expand their property portfolio as their wealth increases.

## 18. Business Ownership

Introduce purchasable businesses that generate income and unlock additional gameplay.

Business categories:
- Corner shops.
- Garages.
- Restaurants.
- Pubs.
- Nightclubs.
- Taxi companies.
- Haulage companies.
- Vehicle dealerships.
- Salvage businesses.
- Warehouses.
- Hotels.

Business management should include:
- Hiring employees.
- Purchasing upgrades.
- Managing stock.
- Assigning vehicles.
- Monitoring revenue and expenses.
- Completing business-related contracts.
- Responding to occasional events.

Keep business management streamlined and accessible.

Passive business income should supplement rather than replace active gameplay.

## 19. Racing

Develop racing as a substantial independent gameplay loop.

Include:
- Underground street races.
- Legal circuit racing.
- Point-to-point races.
- Time trials.
- Drag racing.
- Drift competitions.
- Motorcycle races.
- Vehicle-class championships.

Players should be able to enter events using owned vehicles, earn prize money and unlock exclusive rewards.

Different vehicle classes should have meaningful advantages and disadvantages.

Include racing leaderboards based on local player records.

## 20. NPC and Traffic Simulation

Create the impression of a populated, functioning city.

### Pedestrians

NPCs should:
- Walk along pavements.
- Cross roads.
- Visit selected shops.
- React to weather.
- React to nearby incidents.
- Flee dangerous situations.
- Report crimes.
- Interact with selected environmental objects.
- Enter and exit buildings.

### Traffic

Traffic should:
- Follow UK road rules.
- Use lane navigation graphs.
- Navigate junctions and roundabouts.
- Stop at traffic lights.
- React to accidents.
- Avoid obstacles.
- Yield to emergency vehicles.
- Populate roads dynamically.

### Important NPCs

Persistent named NPCs should include:
- Gang leaders.
- Criminal contacts.
- Business owners.
- Vehicle dealers.
- Racing rivals.
- Police characters.
- Mission-specific characters.

Ordinary NPCs should be dynamically generated and pooled to improve performance.

Only simulate detailed NPC behaviour near the player.

## 21. Dynamic World Events

Introduce events that occur independently of accepted missions.

Examples:
- Police pursuits involving NPCs.
- Traffic accidents.
- Gang encounters.
- Impromptu street races.
- Rare vehicle appearances.
- Cargo opportunities.
- Business disputes.
- Temporary road closures.
- Football match crowds.
- Weather-related incidents.
- Random NPC encounters.

The player should be able to participate, observe or ignore these events.

Avoid constantly interrupting free exploration.

## 22. Mission Framework

Create a reusable, data-driven mission system.

Mission templates should support:
- Transporting.
- Collecting.
- Delivering.
- Retrieving.
- Pursuing.
- Racing.
- Protecting.
- Escaping.
- Investigating.
- Combat encounters.

Each mission should contain configurable:
- Contact.
- Faction.
- Location.
- Objectives.
- Required items.
- Vehicle requirements.
- Difficulty.
- Time constraints.
- Rewards.
- Reputation requirements.
- Police response probability.
- Dynamic complications.
- Success and failure conditions.

Use procedural variations to create repeatable contracts without requiring every mission to be manually scripted.

Supplement these with handcrafted narrative missions, unique heists and major progression milestones.

## 23. Progression and Endgame

The player should naturally progress through several stages.

**Stage 1 — Nobody**
- Minimal money.
- Affordable vehicles.
- Entry-level employment.
- Small criminal contracts.

**Stage 2 — Freelancer**
- Regular income.
- Improved vehicles.
- Established contacts.
- More lucrative missions.

**Stage 3 — Established Operator**
- Owned properties.
- Businesses.
- High-value contracts.
- Multiple faction relationships.

**Stage 4 — Kingpin**
- Major operations.
- Valuable properties.
- Employees.
- Luxury vehicles.
- Significant criminal influence.

**Stage 5 — London Elite**
- Commercial empire.
- Extensive property portfolio.
- Rare vehicle collection.
- Endgame heists.
- Elite racing events.
- Maximum faction reputation.

Players must be able to achieve comparable financial success through legitimate or criminal activities.

There should be no mandatory ending.

## 24. User Interface

Develop a polished, minimalist interface.

The HUD should display:
- Health.
- Stamina.
- Money.
- Wanted level.
- Active objectives.
- Minimap.
- Contextual interactions.

Vehicle HUD should include:
- Speedometer.
- Gear indicator.
- Vehicle damage.
- Fuel, if enabled.
- Navigation.

Implement an interactive smartphone with applications for:
- Contacts.
- Messages.
- Contracts.
- Navigation.
- Banking.
- Vehicle dealerships.
- Underground vehicle contracts.
- Property listings.
- Business management.
- Faction reputation.
- Statistics.

The smartphone should be the principal interface for interacting with the game economy and accepting missions.

Include a full-screen world map with waypoints and selectable points of interest.

## 25. Audio

Create a distinctively British soundscape.

Include:
- Vehicle engines.
- Tyre sounds.
- Traffic.
- Distant sirens.
- Rain and thunderstorms.
- Pedestrian conversations.
- Shop ambience.
- Pub and nightclub ambience.
- British-accented character dialogue.
- Environmental audio.
- Fictional radio stations.

Radio genres should include UK garage, grime, drum and bass, house, rock, classical and talk radio.

Only use original, properly licensed or public-domain audio assets.

## 26. Saving and Persistence

Persist:
- Player appearance.
- Money.
- Inventory.
- Owned vehicles.
- Vehicle modifications.
- Owned properties.
- Businesses.
- Employees.
- Skills.
- Faction reputation.
- Completed missions.
- Unlocked content.
- Statistics.
- Player location.

Use versioned save files, automatic backups and manual saving.

Prevent save duplication exploits and corruption.

Saving and reloading must not cause cleared wanted levels to reactivate.

## 27. Development Architecture

Separate the game into modular systems:

- PlayerController
- CameraController
- InteractionManager
- VehicleController
- VehicleManager
- VehicleOwnershipManager
- VehicleMarketManager
- TrafficManager
- PedestrianManager
- WorldStreamingManager
- CrimeManager
- WantedManager
- PoliceManager
- PrisonManager
- GangManager
- ReputationManager
- MissionManager
- EconomyManager
- InventoryManager
- PropertyManager
- BusinessManager
- RacingManager
- DynamicEventManager
- WeatherManager
- TimeManager
- AudioManager
- SaveManager
- UIManager

Use Godot Resources for configurable vehicles, items, factions, missions, properties and businesses.

Avoid monolithic scripts and unnecessary coupling between systems.

Create developer tools for spawning NPCs, testing missions, changing wanted levels, generating city blocks and inspecting economy values.

## 28. Development Phases

### Phase 1 — Technical Foundation

Build:
- Player movement.
- Third-person camera.
- Interaction framework.
- Voxel asset pipeline.
- Vehicle controller.
- Entering and exiting vehicles.
- Basic saving.
- Small test environment.

Prioritise movement and driving quality before expanding the world.

### Phase 2 — London Vertical Slice

Build approximately 0.25 km² of detailed London.

Include:
- Roads and pavements.
- Terraced housing.
- Shops.
- Starter apartment.
- Garage.
- Police station.
- Five vehicles.
- Pedestrians.
- Traffic.
- Day/night cycle.
- Dynamic weather.

Establish the final graphical identity.

### Phase 3 — Crime Sandbox

Implement:
- Vehicle theft.
- Vehicle resale.
- Gang contacts.
- Drug drop-off contracts.
- Shop robbery gameplay.
- Wanted levels.
- Police pursuits.
- Successful escape.
- Arrests.
- Prison gameplay.
- Basic combat.

Complete the first fully functional criminal progression loop.

### Phase 4 — Economic Progression

Implement:
- Persistent money.
- Vehicle dealerships.
- Vehicle ownership.
- Vehicle customisation.
- Properties.
- Inventory.
- Faction reputation.
- Legal employment.
- Procedural mission generation.

### Phase 5 — Expanded Gameplay

Implement:
- Business ownership.
- Racing.
- Dynamic events.
- Additional gangs.
- Additional criminal activities.
- Larger heists.
- More properties.
- Additional vehicles.

### Phase 6 — London Expansion

Expand into additional districts.

Introduce:
- New architectural styles.
- New road networks.
- Additional interiors.
- Landmarks.
- High-value commercial opportunities.
- Endgame missions.
- Expanded traffic and pedestrian variety.

### Phase 7 — Commercial Release

Focus on:
- Optimisation.
- Bug fixing.
- Economy balancing.
- Animation quality.
- Audio quality.
- Controller support.
- Accessibility.
- Save reliability.
- Steam integration.
- Extensive gameplay testing.

## 29. Initial Release Targets

The initial commercial release should aim for:
- 1–2 km² of dense London environments.
- Three distinct districts.
- 20 driveable vehicles.
- Eight criminal activity categories.
- Four legitimate occupations.
- Three major gangs.
- Ten purchasable properties.
- Three business categories.
- Ten handcrafted contracts.
- Six reusable procedural mission templates.
- Five wanted levels.
- Functional prison gameplay.
- Vehicle theft and resale.
- Vehicle customisation.
- Persistent progression.
- Dynamic traffic, pedestrians and weather.

Expand beyond these targets only after the existing content reaches an appropriate quality standard.

## 30. Scope Restrictions

Do not initially implement:
- Massively multiplayer servers.
- Fully destructible buildings.
- Photorealistic rendering.
- A geographically accurate 1:1 London.
- Enterable interiors for every building.
- Flyable aircraft.
- Complex construction mechanics.
- Fully simulated individual NPC lives.
- Extensive cinematic cutscenes.
- Mobile or console ports.
- Real-world brand licensing.

These features are not necessary to deliver the core experience.

## 31. Critical Design Principles

1. Driving must be genuinely enjoyable.
2. London must feel recognisably British.
3. Crime should be entertaining, varied and rewarding.
4. Police pursuits should be exciting but temporary.
5. Players must always be able to return to unrestricted exploration.
6. Criminal reputation should unlock opportunities rather than create permanent punishment.
7. Vehicle theft should remain a viable independent career.
8. Prison should create additional gameplay rather than excessive inconvenience.
9. Wealth should unlock meaningful assets and opportunities.
10. Every major system should interact with other systems.
11. World density and quality take priority over map size.
12. Polish existing mechanics before introducing additional mechanics.

## 32. Development Instructions

Begin by inspecting any existing project files and establishing the technical architecture.

Create a development roadmap and maintain a persistent development checklist within the repository.

Implement the project incrementally, with each phase producing a functional, playable build.

Do not create empty menus, decorative interfaces or placeholder systems that appear complete but lack functionality.

Test each major mechanic before proceeding.

Use temporary assets when necessary to validate gameplay, then replace them with consistent, high-quality voxel assets.

The first major deliverable should allow the player to leave their apartment, explore a recognisably British neighbourhood, steal a vehicle, sell it, accept a gang delivery contract, encounter a police pursuit, escape or experience prison, receive payment and purchase their own vehicle.

Once this complete gameplay loop is functional and enjoyable, progressively develop the remainder of the specification.

The ultimate objective is to build a distinctive, atmospheric, voxel-based London crime sandbox with the freedom of GTA and the progression of a modern open-world RPG.