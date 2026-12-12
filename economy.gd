extends RefCounted
var g
var balance_time=0.0
var colours=["27648a","913b43","eca027","29795d","dfded2","382b49"]
var tuning=["Paint","Wheels","Kit","Suspension","Engine","Transmission","Brakes","Tyres","Exhaust","Tint","Plate","Trim"]
func tick(dt):
	balance_time+=dt
	if balance_time<120: return
	balance_time=0
	var income=0
	for id in g.s.houses: income+=int(g.db.property[id]*.004)
	for id in g.s.biz:
		var b=g.s.biz[id]
		var revenue=0
		if b.stock>0:
			revenue=int(g.db.shops[id]*.009)*(1+b.level)+b.staff*240+(380 if b.car!="" else 0)
			b.stock-=1
		b.revenue+=revenue
		b.cost+=b.staff*100
		income+=revenue-b.staff*100
	if income: g.pay(maxi(-g.s.money,income),"Rent and trading")
func buy(id):
	var key=str(id)
	if key in g.s.fleet: return g.say("Already owned")
	if g.sentence_locked(): return
	if g.spend(g.db.cars[id][2],"Bought "+g.db.cars[id][0]):
		g.s.fleet[key]={"hp":100,"mods":{},"boot":0,"fuel":100,"impounded":false}
		if g.room=="" and not g.p.car: call_car(key)
		else: g.say("Stored • call from Garage outside")
func call_car(key):
	if g.sentence_locked() or g.room!="" or g.p.car or g.jobs.busy(): return g.say("Stand outside on foot between jobs")
	var v=g.s.fleet[key]
	if v.impounded and not g.spend(260,"Impound release"): return
	v.impounded=false
	for c in g.st.cars.duplicate():
		if c.status=="owned" and str(c.id)==key:
			g.sync_car(c)
			g.st.remove(c)
	var p=g.pos()
	var x=g.city.X[g.closest(g.city.X,p.x)]
	var z=g.city.Z[g.closest(g.city.Z,p.y)]
	var at=Vector2(p.x,z+4)
	if abs(p.x-x)<abs(p.y-z) and abs(p.y)>36: at=Vector2(x-4,p.y)
	var c=g.st.spawn(int(key),at,"owned",v.mods)
	c.hp=v.hp
	c.fuel=v.fuel
	c.boot=v.boot
	g.p.enter(c)
	g.ui.close()
	g.say("Delivered • "+g.db.cars[int(key)][0])
func tune(k):
	var c=g.p.car
	if not c or c.status!="owned": return g.say("Enter your own vehicle")
	if k in c.mods and k not in ["Plate","Paint"]: return
	if not g.spend(160,k): return
	c.mods[k]=true
	if k=="Paint": c.mods[k]=colours.pick_random()
	if k=="Plate": c.mods[k]="SE"+str(randi_range(10,99))+" VXL"
	var old=c.node
	c.node=g.city.vehicle(g.db.cars[c.id],c.mods)
	g.add_child(c.node)
	c.node.transform=old.transform
	old.queue_free()
	g.sync_car(c)
func manage(id,action):
	var b=g.s.biz[id]
	match action:
		"Hire":
			if g.spend(500,"Employee"): b.staff+=1
		"Stock":
			if g.spend(280,"Stock"): b.stock+=8
		"Expand":
			if g.spend((b.level+1)*1800,"Upgrade"): b.level+=1
		"Assign":
			if g.s.fleet.is_empty(): return g.say("Buy a vehicle first")
			var key=g.s.fleet.keys()[0]
			for item in g.s.biz.values():
				if item.car==key: item.car=""
			b.car=key
func purchase(id):
	if id in g.db.property:
		if not id in g.s.houses and g.spend(g.db.property[id],id): g.s.houses.append(id)
	elif not id in g.s.biz and g.spend(g.db.shops[id],id):
		g.s.biz[id]={"staff":0,"stock":5,"level":0,"car":"","cost":0,"revenue":0}
func equip(id):
	if id in g.s.items and id in ["Club","Sidearm"]: return
	if not g.spend(g.db.gear[id],id): return
	match id:
		"First aid": g.hp=100
		"Armour": g.s.armour=100
		"Magazine": g.s.ammo+=16
		"Sidearm":
			g.s.items[id]=1
			g.s.clip=8
		_: g.s.items[id]=1
func stage():
	var i=0
	for n in [2500,25000,250000,2500000]:
		if g.s.earned>=n: i+=1
	return ["Nobody","Freelancer","Operator","Kingpin","London Elite"][i]
