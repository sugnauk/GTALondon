extends Node
var g
var cars=[]
var people=[]
var event=""
var event_at=Vector2.ZERO
var next_event=52
var expire=0.0
var phase=true
var cooldown=0.0
func spawn(id,pos,status="street",mods={},yaw=-PI/2):
	var n=g.city.vehicle(g.db.cars[id],mods)
	g.add_child(n)
	n.position=g.v3(pos)
	n.rotation.y=yaw
	var c={"id":int(id),"node":n,"mods":mods,"hp":100.0,"fuel":100.0,"status":status,"route":[],"speed":0.0,"boot":0,"lock":0.0}
	cars.append(c)
	return c
func remove(c):
	if g.jobs.loan==c: g.jobs.loan=null
	if c==g.p.car: g.p.leave()
	c.node.queue_free()
	cars.erase(c)
func near_car():
	var best=null
	var dist=5.4
	for c in cars:
		var d=c.node.position.distance_to(g.p.position)
		if d<dist and c.speed<6 and c.status!="event":
			best=c
			dist=d
	return best
func resale(c):
	var price=g.db.cars[c.id][2]
	var bonus=1.7 if c.id==g.demand() else 1.0
	if g.s.biz.has("Salvage"): bonus*=1.24
	return int((930+sqrt(price)*5)*(.3+.007*c.hp)*bonus*(1+.035*g.s.rep[2]+.001*g.s.skills.get("Negotiation",0)))
func sell(c):
	var stolen=c.status=="stolen"
	if c not in cars or (not stolen and c.status!="owned"): return
	var cash=resale(c) if stolen else int(g.db.cars[c.id][2]*.006*c.hp)
	if stolen:
		g.s.rep[2]+=1
		g.s.sales+=1
		if "spot" in c: g.s.sold.append([c.spot,g.clock+180])
		g.skill("Negotiation",35)
	else: g.s.fleet.erase(str(c.id))
	remove(c)
	g.pay(cash,"Vehicle sold")
	g.waypoint=null
	g.save()

func foot(pos,colour="",role="Local"):
	var n=g.city.person(colour if colour else ["596876","b74f42","4a735b","553d58","ad8158"].pick_random())
	g.add_child(n)
	n.position=g.v3(pos)
	var person={"node":n,"role":role,"dir":1,"home":pos,"panic":0.0,"hp":100,"wait":0.0}
	people.append(person)
	return person
func setup(game):
	g=game
	park(0,Vector2(-36,274))
	for i in 20:
		park(i,Vector2(-141+i*13,154))
	for z in g.city.Z:
		for x in [-411,-231,-77,98,213,352]:
			if z!=150: park(randi()%16,Vector2(x,z-4),PI/2)
	for f in g.db.factions:
		var actor=foot(g.db.sites[f[2]]+Vector2(2,0),f[3],f[1])
		g.city.sign3(actor.node,f[1],Vector3.UP*2.2,0,.008).billboard=BaseMaterial3D.BILLBOARD_ENABLED
	for i in 7: foot(Vector2(-12+i*4,724),"db8147","Inmate")
	for i in 32:
		var a=foot(Vector2(-155+i*9,263 if i%2 else 277))
		a.dir=[-1,1].pick_random()
	for i in 18:
		var c=spawn([10,9,11,0,2,7,13,1,5][i%9],Vector2.ZERO)
		route(c,i)
func route(c,i):
	var p=g.pos()
	var x=clampi(g.closest(g.city.X,p.x)+i%3-2,0,5)
	var z=clampi(g.closest(g.city.Z,p.y)+i%2-1,0,7)
	if z==3: z=4 if p.y>0 else 2
	var a=g.city.X[x]-2.5
	var b=g.city.X[x+1]+2.5
	var u=g.city.Z[z]-2.5
	var v=g.city.Z[z+1]+2.5
	# Eastbound on north side, southbound on east side.
	c.route=[Vector2(a,u),Vector2(b,u),Vector2(b,v),Vector2(a,v)]
	for j in i%4: c.route.append(c.route.pop_front())
	c.node.position=g.v3(c.route.back().lerp(c.route.front(),randf_range(.12,.87)))
	c.speed=7.0
func tick(dt):
	cooldown-=dt
	var p=g.pos()
	var green=int(g.clock/7)%2==0
	if phase!=green:
		phase=green
		for l in g.city.lights: l.material_override=g.city.parts["3afb93" if green else "ff353d"]
	for i in cars.size():
		var c=cars[i]
		var n=c.node
		var q=g.flat(n.position)
		var dist=q.distance_to(p)
		if c==g.p.car: continue
		n.visible=dist<165
		if not c.route.is_empty() and dist>240 and g.room=="": route(c,i)
		elif dist<165 and not c.route.is_empty():
			var end=c.route[0]
			var dir=q.direction_to(end)
			var horiz=abs(dir.x)>.7
			var left=q.distance_to(end)
			var stop=left<13 and left>7 and horiz!=phase and c.id!=11
			if (p-q).dot(dir)>0 and (q+dir*4).distance_to(p)<3.1: stop=true
			for other in cars:
				if other==c or not other.node.visible: continue
				if other.node.position.distance_to(n.position+g.v3(dir)*4)<2.9: stop=true
			if g.st.event in ["Closure","Collision"] and q.distance_to(event_at)<8 and (event_at-q).dot(dir)>0: stop=true
			if g.law.level>1 and dist<18 and c.id!=11: stop=true
			c.speed=move_toward(c.speed,0 if stop else (17 if c.status=="event" else (12 if c.id==11 else 8)),dt*12)
			n.get_node("Stop").visible=stop
			g.city.roll(n,c.speed*dt)
			n.position=g.v3(q.move_toward(end,dt*c.speed))
			n.rotation.y=lerp_angle(n.rotation.y,atan2(-dir.x,-dir.y),minf(1,dt*7))
			if left<.4: c.route.append(c.route.pop_front())
		if g.p.car and dist<2.85 and cooldown<=0 and abs(g.p.speed)>3:
			g.p.crash()
			cooldown=.7
			c.hp=maxf(0,c.hp-15)
			if c.id==11: g.law.report(2)
	for a in people:
		var n=a.node
		var dist=n.position.distance_to(g.p.position)
		if a.role=="Local" and dist>116 and g.room=="":
			var y=g.city.Z[g.closest(g.city.Z,p.y-28+randf()*56)]
			a.home=Vector2(clampf(p.x+randf_range(-90,90),-460,460),y+[-7,7].pick_random())
			n.position=g.v3(a.home)
			a.hp=100
			a.panic=0
		n.visible=dist<95
		if not n.visible: continue
		if a.hp<=0:
			n.visible=false
			a.wait-=dt
			if a.wait<0:
				a.hp=100
				n.rotation.z=0
			continue
		n.rotation.z=0
		if a.role not in ["Local","Inmate","Rival"]: continue
		a.panic=maxf(0,a.panic-dt)
		var dir=Vector2(a.dir,0)
		var pace=1.35 if not g.sky.wet else 2.1
		if dist<13 and (g.law.level or abs(g.p.speed)>12): a.panic=4
		if a.panic: pace=5
		if abs(n.position.x-a.home.x)>(4 if a.role=="Inmate" else 33): a.dir=signf(a.home.x-n.position.x)
		if a.role=="Rival":
			if g.jobs.active.is_empty() or dist>45: continue
			dir=g.flat(n.position).direction_to(p)
			pace=3.5
			if dist<2.1: g.hurt(dt*11)
		n.position+=g.v3(dir)*dt*pace
		n.rotation.y=atan2(-dir.x,-dir.y)
		g.city.animate(n,g.clock*pace*3,.61)
	if g.clock>next_event and g.room=="":
		next_event=g.clock+randf_range(65,104)
		expire=g.clock+48
		event=["Lost cargo","Match crowd","Rare motor","Street sprint","Broken down","Flood","Dispute","Closure","Collision","Chase"].pick_random()
		event_at=Vector2(clampf(p.x+44,-459,459),g.city.Z[g.closest(g.city.Z,p.y)]+4)
		g.ambient.event(event,event_at)
		if event=="Rare motor": spawn(17,event_at)
		if event=="Broken down": spawn(7,event_at).hp=15
		if event=="Flood": g.sky.weather=3
		if event=="Match crowd":
			for a in people.slice(13,28): a.node.position=g.v3(event_at+Vector2(randf_range(-6,6),3))
		if event=="Dispute":
			for id in g.s.biz: g.s.biz[id].stock=0
		g.say(event+" nearby • see map")
	if g.clock>expire: event=""

func park(id,point,yaw=-PI/2):
	var key="%d/%d"%[point.x,point.y]
	for item in g.s.sold:
		if item[0]==key and item[1]>g.clock: return
	var c=spawn(id,point,"street",{},yaw)
	c.spot=key
