extends Node3D
var db=preload("res://london.tres")
var city=preload("res://city.gd").new()
var p=preload("res://driver.gd").new()
var sky=preload("res://atmosphere.gd").new()
var audio=preload("res://audio.gd").new()
var saves=preload("res://saves.gd").new()
var clock=0.0
var room="Home"
var s={"version":1,"coat":"e2683c","look":[0,0,0,0,0],"money":500,"thefts":0,"fuel_on":false,"skills":{}}
func skill(id,dt):
	s.skills[id]=minf(100,s.skills.get(id,0)+dt*.1)
var ambient=preload("res://ambient.gd").new()
var activities=preload("res://activities.gd").new()
var st=preload("res://streets.gd").new()
var law=preload("res://law.gd").new()
var jobs=preload("res://missions.gd").new()
var ui=preload("res://hud.gd").new()
var progress=preload("res://progression.gd").new()
var economy=preload("res://economy.gd").new()
var waypoint=null
var message=""
var timeout=0.0
var hp=100.0
var reload_time=0.0
var auto=15
var stream_time=0.0
var marker=Node3D.new()
var testing=false
var last_shop=-80.0
var elbow=false
func _ready():
	s.merge({"rep":[0,0,0,0,0,0],"done":{},"items":{},"ammo":0,"clip":0,"armour":0,"sales":0,"escapes":0,"arrests":0,"fleet":{},"houses":[],"biz":{},"records":{},"messages":[],"location":[-40,279],"room":"Home","cashbox":0,"earned":0,"time":0.0,"stored":{},"sentence":0,"cooldown":-80.0,"sold":[],"health":100.0})
	if not testing: s.merge(saves.read(),true)
	hp=s.health
	last_shop=s.cooldown
	clock=s.time
	s.sold=s.sold.filter(func(row): return row[1]>clock)
	stream_time=clock
	auto=clock+15
	room=s.room
	for n in [city,sky,audio,p,st,law,jobs,ui,marker,activities,ambient]: add_child(n)
	city.build(db)
	if "shadow_mode" in s: sky.sun.shadow_enabled=s.shadow_mode
	p.setup(self)
	p.position=v3(Vector2(s.location[0],s.location[1]))
	if room!="": p.position=city.indoor
	st.setup(self)
	activities.setup(self)
	ambient.setup(self)
	activities.decorate(room)
	law.setup(self)
	law.sentence=s.sentence
	if law.sentence>0:
		room="Prison"
		p.position=city.jail
	jobs.g=self
	economy.g=self
	ui.g=self
	city.part(marker,"Pin",Vector3.UP*4,Vector3(.29,6,.29),"ffde91")
	for i in 16: city.b(cos(TAU*i/16)*3,.11,sin(TAU*i/16)*3,.81,.14,.81,"ffc854")
	city.flush(marker)
	if room=="": city.stream(pos())
	p.view(.1)
	st.next_event=clock+50
	say("Welcome home • E to leave   /   P for work" if room=="Home" else "Welcome back")
func closest(arr,value):
	var idx=0
	for i in arr.size():
		if abs(arr[i]-value)<abs(arr[idx]-value): idx=i
	return idx
func pos(): return flat(p.position)
func flat(v): return Vector2(v.x,v.z)
func v3(v): return Vector3(v.x,0,v.y)
func mark(id):
	waypoint=db.sites[id]
func target():
	if room!="": return null
	return jobs.target() if jobs.busy() else waypoint
func demand(): return [0,1,9,3,7,5,16,2,4][(int(clock/155)+int(s.sales))%9]
func say(t):
	message=t
	timeout=clock+4
	s.messages.push_front(t)
	s.messages.resize(mini(15,s.messages.size()))
func pay(amount,reason):
	s.money+=int(amount)
	if amount>0: s.earned+=int(amount)
	say(reason+"   "+("+£" if amount>=0 else "−£")+str(absi(amount)))
	audio.beep(570)
func spend(cost,title):
	if cost>s.money:
		say("Need £"+str(int(cost-s.money))+" more")
		return false
	pay(-cost,title)
	return true
func sync_car(c):
	if c.status!="owned": return
	var v=s.fleet[str(c.id)]
	for k in ["mods","boot","hp","fuel"]: v[k]=c[k]
func save():
	if testing: return
	for c in st.cars: sync_car(c)
	s.health=hp
	s.cooldown=last_shop
	s.time=clock
	s.room=room
	s.location=[p.position.x,p.position.z]
	s.sentence=maxf(0,law.sentence)
	if not saves.write(s): say("Save unavailable • check storage")
	elif message=="Saving progress": say("Progress saved")
func nearest():
	var best=""
	var dist=6.2
	for id in db.sites:
		var d=db.sites[id].distance_to(pos())
		if d<dist:
			dist=d
			best=id
	return best
func use():
	if law.sentence>0:
		law.prison_use()
		return
	if room!="":
		p.position=v3(db.sites[room])
		p.yaw=-1.24 if int(db.sites[room].y)-9 in city.Z else -1.90
		p.position.z+=-2.5 if int(db.sites[room].y)-9 in city.Z else 2.5
		p.avatar.rotation.y=p.yaw
		room=""
		activities.decorate(room)
		city.stream(pos())
		return
	if activities.ladder(): return
	if jobs.interact(): return
	if st.event!="" and pos().distance_to(st.event_at)<8:
		if st.event=="Street sprint": jobs.start_race("Drag")
		else: pay(640,"Local assistance")
		st.event=""
		return
	var id=nearest()
	if p.car:
		if pos().distance_to(db.sites.Salvage)<14 and p.car.status=="stolen":
			if law.level: say("Lose the police before selling")
			elif jobs.loan==p.car: say("Finish the collection first")
			else: st.sell(p.car)
		elif pos().distance_to(db.sites.Garage)<14: ui.open("Workshop")
		else: say("F to exit • U for workshop")
		return
	if id=="":
		var near=st.near_car()
		if near: p.enter(near)
		else: say("Move closer • M opens map")
		return
	if law.level: return say("Lose your wanted level first")
	if id=="Motors": ui.open("Dealers")
	elif id=="Garage": ui.open("Garage")
	elif id=="Circuit": ui.open("Racing")
	elif id=="Hospital":
		if spend(75,"Treatment"): hp=100
	elif id in db.property and id not in s.houses: ui.open("Property")
	elif id in ["Brixton","Wharf","Quay","Salvage","Neon"]: ui.open("Contracts")
	else:
		room=id
		activities.decorate(id)
		p.position=city.indoor
		p.yaw=0
		say(id+" • P to plan or shop, E to leave")
func crime():
	if room!="" or law.sentence>0: return
	var id=nearest()
	if id in ["Market","Jewels","Bank","Bistro","Crown","Hotel","Motors"] and clock-last_shop>65:
		last_shop=clock
		var stars=5 if id=="Bank" else (3 if id=="Jewels" else 2)
		pay(stars*410,"Till taken")
		law.report(stars,true)
	else: say("Find an open till • shops reset in 65s")
func hurt(amount):
	if p.dodge>0: return
	if Input.is_key_pressed(KEY_B) or p.crouch: amount*=.24
	var absorbed=minf(s.armour,amount)
	s.armour-=absorbed
	hp-=amount-absorbed
func hospital():
	p.leave()
	law.clear()
	jobs.cancel()
	room=""
	p.position=v3(db.sites.Hospital)
	hp=100
	pay(-mini(s.money,250),"Hospital")
	save()
func attack():
	if room!="" or p.car or p.hit>0 or reload_time>0: return
	var aim=Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and s.items.has("Sidearm")
	var reach=2.7
	if aim:
		if s.clip<=0: return say("R to reload")
		s.clip-=1
		reach=46
		p.pitch-=.05
		audio.beep(73,.17,-9,1)
	p.hit=.32
	skill("Shooting" if aim else "Strength",8)
	for a in st.people:
		var delta3=a.node.position-p.position
		if a.hp<=0 or delta3.length()>reach: continue
		if aim and -p.camera.global_basis.z.dot(delta3.normalized())<.94: continue
		a.hp-=65 if aim else (45 if s.items.has("Club") else 26)
		a.panic=4
		a.wait=14
		if a.hp<=0: activities.fall(a)
		if a.role!="Rival": law.report(2 if aim else 1)
		return
	if aim: law.report(2)
func _physics_process(dt):
	if ui.page!="": return
	clock+=dt
	p.camera.far=55 if room!="" else 305
	p.tick(dt)
	activities.tick(dt)
	ambient.tick(dt)
	sky.tick(self,dt)
	st.tick(dt)
	law.tick(dt)
	jobs.tick(dt)
	audio.tick(self,dt)
	economy.tick(dt)
	if hp<=0: hospital()
	if reload_time>0:
		reload_time-=dt
		p.hit=.28
		if reload_time<=0:
			var rounds=mini(8-s.clip,s.ammo)
			s.clip+=rounds
			s.ammo-=rounds
	if clock>=auto:
		auto=clock+22
		save()
	if room=="" and clock>=stream_time:
		stream_time=clock+.45
		city.stream(pos())
		if waypoint!=null and pos().distance_to(waypoint)<4 and waypoint!=db.sites.Salvage: waypoint=null
	marker.visible=target()!=null
	if marker.visible:
		marker.position=v3(target())
		marker.rotation.y+=dt
	ui.queue_redraw()
func _input(e):
	if not ui.g: return
	if e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED and ui.page=="":
		p.yaw-=e.relative.x*.004
		p.pitch=clampf(p.pitch+e.relative.y*.003,-.12,1.1)
		p.look_time=1.6
	if not e.is_pressed() or e.is_echo(): return
	var k=0
	if e is InputEventKey: k=e.keycode
	if e is InputEventJoypadButton:
		k={0:KEY_SPACE,1:KEY_ESCAPE,2:KEY_E,3:KEY_F,6:KEY_P,11:KEY_UP,12:KEY_DOWN,13:KEY_LEFT,14:KEY_RIGHT,4:KEY_Q}.get(e.button_index,0)
		if ui.page!="" and e.button_index==0: k=KEY_ENTER
	if ui.page!="":
		ui.input_event(e,k)
		return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED: attack()
		else: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	match k:
		KEY_ESCAPE: Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		KEY_P,KEY_TAB: ui.open("Phone")
		KEY_M: ui.open("Map")
		KEY_E: use()
		KEY_F:
			if room!="": return
			if p.car:
				if abs(p.speed)<6: p.leave()
				else: say("Slow down first")
			else:
				var c=st.near_car()
				if c: p.enter(c)
				else: say("Stand beside a stopped vehicle")
		KEY_SPACE: p.jump=true
		KEY_G: crime()
		KEY_T:
			if room=="" and not sentence_locked() and not jobs.busy():
				p.leave()
				p.position=v3(db.sites.Home)
				p.yaw=-1.24
				say("Returned home • Garage recovers your car")
		KEY_X:
			if law.level: law.arrest()
		KEY_H: audio.beep(266,.34)
		KEY_L: p.lamp.visible=not p.lamp.visible
		KEY_U: ui.open("Workshop")
		KEY_Q: attack()
		KEY_R:
			if p.car:
				audio.radio=(audio.radio+1)%audio.stations.size()
				say(audio.stations[audio.radio])
			elif s.ammo>0: reload_time=1.1
		KEY_V: p.dodge=.27
		KEY_F3:
			if OS.is_debug_build(): ui.open("Developer")
func sentence_locked(): return law.level>0 or law.sentence>0
