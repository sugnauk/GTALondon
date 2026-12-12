extends Node
var g
var level=0
var search=0.0
var last=Vector2.ZERO
var caught=0.0
var units=[]
var sentence=0.0
var task=0
var escape=0
var work=0
var heli
var blocks=[]
func setup(game):
	g=game
	heli=Node3D.new()
	g.add_child(heli)
	g.city.b(0,0,0,2,1.8,4,"1a263b")
	g.city.b(0,.4,3,.55,.5,4,"ebc239")
	g.city.b(0,.21,-1.93,1.87,.8,.29,"698da2")
	g.city.flush(heli)
	g.city.part(heli,"Rotor",Vector3.UP*1.15,Vector3(11,.12,.26),"262732")
	heli.hide()
func report(severity,guaranteed=false):
	if sentence>0: return
	var witness=guaranteed or severity>1 or level>0
	for a in g.st.people:
		if a.node.position.distance_to(g.p.position)<24 and a.hp>0:
			witness=true
			a.panic=6
	if witness: alert(mini(5,maxi(severity,level+1)))
	else: g.say("No witnesses")
func alert(n):
	level=n
	if level==0:
		clear()
		return
	last=g.pos()
	search=0
	while units.size()<[0,1,2,3,5,7][level]:
		var i=units.size()
		var motor=level>=2 and i%3!=2
		var node=g.city.vehicle(g.db.cars[11]) if motor else g.city.person("1d2944" if level<4 else "11121c")
		var body=CharacterBody3D.new()
		body.collision_layer=4
		body.collision_mask=1
		g.add_child(body)
		body.add_child(node)
		var col=CollisionShape3D.new()
		col.shape=BoxShape3D.new()
		col.shape.size=Vector3(1.4,1.4,2.7) if motor else Vector3(.55,1.7,.55)
		col.position.y=.88
		body.add_child(col)
		var road=g.city.Z[g.closest(g.city.Z,last.y)]
		body.position=Vector3(clampf(last.x+(-1 if i%2 else 1)*(24+i*7),-485,485),0,road+(i%3-1)*2.5)
		units.append({"body":body,"motor":motor,"node":node})
	if level>=4 and blocks.is_empty():
		var node=StaticBody3D.new()
		g.add_child(node)
		node.position=g.v3(Vector2(g.city.X[g.closest(g.city.X,last.x)],g.city.Z[g.closest(g.city.Z,last.y)]+14))
		var shape=CollisionShape3D.new()
		shape.shape=BoxShape3D.new()
		shape.shape.size=Vector3(7,1.4,1)
		shape.position.y=.7
		node.add_child(shape)
		for i in 7: g.city.b(i-3,.7,0,1,1.4,1,"f65131" if i%2 else "f4e8c1")
		g.city.flush(node)
		blocks.append(node)
	heli.visible=level==5
func clear():
	for u in units: u.body.queue_free()
	for b in blocks: b.queue_free()
	blocks.clear()
	units.clear()
	heli.hide()
	level=0
	search=0
	caught=0
func tick(dt):
	if sentence>0:
		sentence-=dt
		if sentence<=0: release(false)
		return
	if level==0: return
	var seen=false
	var close=false
	var p=g.pos()
	for u in units:
		var body=u.body
		var q=g.flat(body.position)
		var dist=q.distance_to(p)
		if dist<(31 if g.p.crouch and not g.p.car else (42 if level==1 else 53+level*8)):
			var query=PhysicsRayQueryParameters3D.create(body.position+Vector3.UP*1.4,g.p.position+Vector3.UP,1)
			if body.get_world_3d().direct_space_state.intersect_ray(query).is_empty():
				last=p
				seen=true
				if dist<3.5 and abs(g.p.speed)<4: close=true
				if level==5 and dist<16: g.hurt(dt*3)
		var dir=q.direction_to(last)
		body.rotation.y=atan2(-dir.x,-dir.y)
		var pace=4.5+level*.42
		if u.motor:
			pace=11+level*2.05
			u.node.get_node("Blue").visible=sin(g.clock*17)>0
		else: g.city.animate(u.node,g.clock*12,.7)
		body.velocity=g.v3(dir)*pace if q.distance_to(last)>1.7 else Vector3.ZERO
		body.move_and_slide()
		if u.motor: g.city.roll(u.node,body.velocity.length()*dt)
	if level==5:
		heli.position=heli.position.move_toward(g.v3(last)+Vector3.UP*26,dt*22)
		heli.get_node("Rotor").rotate_y(dt*35)
		if g.flat(heli.position).distance_to(p)<36 and abs(p.y-211)>12:
			seen=true
			last=p
	caught=clampf(caught+dt*(1 if close else -2),0,4)
	if caught>2.6:
		arrest()
		return
	search=0 if seen else search+dt
	if search>6+level*2:
		clear()
		g.s.escapes+=1
		g.say("Search ended • free to roam")
		g.save()

func arrest():
	var stars=level
	clear()
	g.s.arrests+=1
	g.jobs.cancel()
	if g.p.car:
		var c=g.p.car
		if c.status=="owned": g.s.fleet[str(c.id)].impounded=true
		g.sync_car(c)
		g.st.remove(c)
	g.s.items.erase("Sidearm")
	g.s.ammo=0
	g.s.money=maxi(0,g.s.money-100*stars)
	g.p.position=g.v3(g.db.sites.Station)
	if stars>=2:
		sentence=25+stars*12
		g.room="Prison"
		g.p.position=g.city.jail
		work=0
		task=0
		escape=0
		g.say("Sentence • laundry and yard shifts cut time")
	else: g.say("Cautioned • £100 fine")
	g.save()

func release(fled):
	sentence=0
	g.room=""
	g.p.position=g.v3(g.db.sites.Gate)
	clear()
	if fled: alert(3)
	else: g.say("Released • record cleared")
	g.save()

func prison_use():
	var q=g.pos()
	if q.distance_to(Vector2(0,701))<4:
		if g.s.money>=500:
			g.s.money-=500
			release(false)
		else: g.say("Early release costs £500")
	elif q.distance_to(Vector2(0,730))<4:
		escape=1
		g.say("Escape • touch the yard flag, then the canteen")
	elif q.distance_to(Vector2(12,719))<4:
		if escape==1:
			escape=2
			g.say("Canteen marker • E to escape")
		else:
			g.skill("Strength",50)
			if work==1:
				work=0
				sentence-=14
			g.say("Yard • return to laundry")
	elif q.distance_to(Vector2(-12,719))<4:
		if work==0:
			work=1
			sentence-=14
			g.pay(80,"Laundry • next shift in yard")
		else: g.say("Yard shift next")
	elif q.distance_to(Vector2(0,710))<4:
		if escape==2: release(true)
		else:
			g.hp=100
			g.say("Canteen • health restored")
	else: g.say("Approach laundry, yard, contact, canteen or exit")
