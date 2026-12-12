extends Resource
# model, class, price, m/s, acceleration, steering, body colour
@export var cars = [
 ["Midge","Hatch",2500,32,8,2.2,"25918a"],["Marlowe","Saloon",6200,39,9,1.9,"b53d32"],
 ["Hound","SUV",14500,37,8,1.65,"47617c"],["Falcon","Sport",65000,51,13,2.15,"ffac27"],
 ["Comet","Super",1500000,68,18,2.3,"e14628"],["Duke","Classic",38000,40,10,1.7,"285244"],
 ["Hornet","Bike",3900,44,12,2.7,"e0cb53"],["Parcel","Van",9000,30,7,1.55,"d5d9d3"],
 ["Ox","Lorry",29000,27,5,1.25,"536693"],["Hackney","Taxi",8000,34,8,2,"181c26"],
 ["Meridian 12","Bus",54000,24,4,1.1,"d92332"],["Patrol","Police",40000,47,13,2,"eeeeed"],
 ["Mercy","Ambulance",45000,36,9,1.5,"dfde61"],["Bramble","Hatch",4700,35,9,2.1,"855483"],
 ["Abbey","Saloon",11500,42,10,1.8,"d7c8ab"],["Regent","SUV",35000,40,10,1.55,"232633"],
 ["Velvet","Sport",93000,56,14,2.1,"456ae3"],["Tempest","Super",720000,63,16,2.15,"7fcc63"],
 ["Bulldog","Classic",24000,36,9,1.6,"8a3344"],["Viper","Bike",16000,54,15,2.45,"343844"]]
@export var factions = [
 ["Borough Syndicate","Liv","Brixton","ef735a",0],["Docklands Collective","Tariq","Quay","4cc7ce",8],
 ["Underground Motor Club","Bea","Salvage","ffba44",3],["Night Network","Kit","Neon","c582ed",5],
 ["Consortium","Mo","Wharf","96adff",4],["Independent","Flo","Market","86df99",7]]
@export var property = {"Bedsit":25000,"Lockup":12000,"Terrace":82000,"Villa":360000,"Penthouse":850000,"Loft":500000,"Depot":105000,"Manor":1600000,"Arcade":5000000,"Studio":43000}
@export var shops = {"Market":30000,"Garage":60000,"Bistro":78000,"Crown":95000,"Neon":150000,"Cabs":65000,"Freight":120000,"Motors":180000,"Salvage":80000,"Quay":170000,"Hotel":350000}
@export var gear = {"Armour":350,"Club":240,"Sidearm":7200,"Magazine":160,"First aid":90}
@export var sites = {
 "Home":Vector2(-40,279),"Salvage":Vector2(86,261),"Brixton":Vector2(43,279),"Market":Vector2(-87,261),
 "Motors":Vector2(104,159),"Garage":Vector2(-37,141),"Cabs":Vector2(-112,159),"Bedsit":Vector2(-90,279),
 "Lockup":Vector2(68,279),"Hospital":Vector2(-59,389),"Station":Vector2(51,371),"Gate":Vector2(221,389),
 "Circuit":Vector2(-209,371),"Depot":Vector2(209,159),"Quay":Vector2(393,141),"Freight":Vector2(367,279),
 "Crown":Vector2(64,-45),"Bank":Vector2(76,-151),"Jewels":Vector2(-76,-169),"Bistro":Vector2(-98,-45),
 "Wharf":Vector2(360,-45),"Neon":Vector2(220,-151),"Arcade":Vector2(222,-319),"Hotel":Vector2(-221,-151),
 "Manor":Vector2(-389,-169),"Villa":Vector2(-384,-319),"Penthouse":Vector2(415,-151),"Studio":Vector2(52,-319),
 "Terrace":Vector2(-94,-301),"Loft":Vector2(399,-45),"Park":Vector2(-220,-319),"Arches":Vector2(245,261)}
# Name, faction, route, base pay, rep gate, response, mode, vehicle index, seconds
@export var jobs=[
 ["Violet • gang drop",0,["Brixton","Garage"],1800,0,2,"Courier",-1,200],
 ["Red letter • parcels",5,["Market","Motors"],1100,0,0,"Delivery",-1,220],
 ["Night bus",5,["Station","Brixton","Crown","Park"],5100,0,0,"Passengers",10,280],
 ["Cab shift",5,["Cabs","?"],2300,0,0,"Passengers",9,185],
 ["Haulage",5,["Freight","Quay","Depot"],4800,0,0,"Cargo",8,190],
 ["Roadside mechanic",5,["Garage","?"],1750,0,0,"Repair",-1,160],
 ["Chauffeur",5,["Hotel","Manor","Wharf"],8900,2,0,"Passengers",14,185],
 ["Recovery",5,["?","Garage"],3200,0,0,"Recovery",7,180],
 ["Security detail",5,["Bistro","Bank"],3700,0,0,"Protect",-1,220],
 ["Midnight manifest",1,["Quay","Arches","Freight"],4800,0,2,"Contraband",7,170],
 ["Missing shipment",1,["Depot","Quay"],3100,0,1,"Retrieve",-1,215],
 ["Warehouse siege",1,["Freight","Depot","Quay"],9300,2,3,"Protect",-1,230],
 ["Black ice • three drops",0,["Brixton","Cabs","Market","Neon"],5200,1,2,"Courier",-1,165],
 ["Rival colours",0,["Brixton","Arches"],4200,1,1,"Fight",-1,150],
 ["Collectors club",2,["Salvage"],4500,0,2,"Acquire",3,240],
 ["Unicorn",2,["Salvage"],43000,4,4,"Acquire",4,180],
 ["Backstage pass",3,["Neon","?","Crown"],3500,0,1,"Stolen goods",-1,215],
 ["Cut glass",3,["Neon","Jewels","Arches"],18000,2,3,"Heist",-1,210],
 ["Corporate secrets",4,["Wharf","Bank","Hotel"],7300,0,2,"Investigate",-1,240],
 ["Armoured convoy",4,["Wharf","Bank","Depot"],24000,2,4,"Protect",2,245],
 ["The last bell",4,["Hotel","Jewels","Bank","Quay"],92000,5,5,"Heist",-1,330],
 ["Boardroom",5,["Wharf","Hotel","Manor"],85000,8,0,"Executive",15,195],
 ["Stock run",5,["Depot","?"],6300,0,0,"Stock",7,225]]
@export var races={
 "Drag":[[0,270],[140,270],[300,270],[480,270]],
 "South circuit":[[0,270],[140,270],[140,150],[0,150],[0,270]],
 "River sprint":[[0,150],[0,-36],[140,-36],[300,-36],[300,-160]],
 "Street • illegal":[[140,270],[300,270],[300,36],[0,36],[0,270]],
 "Time trial":[[0,36],[-175,36],[-330,36],[-330,-160],[0,-160]],
 "Drift":[[0,270],[140,270],[140,380],[0,380],[0,270]],
 "Bike cup":[[0,150],[300,150],[300,36],[0,36],[0,150]],
 "Sport championship":[[0,150],[300,150],[300,-160],[0,-160],[0,150],[300,150],[300,-160],[0,-160],[0,150]]}
