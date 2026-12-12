extends SceneTree
var game
var failures=0
func check(ok,label):
	if ok: print("PASS ",label)
	else:
		failures+=1
		push_error(label)
func _initialize(): run.call_deferred()
func run():
	game=load("res://London.tscn").instantiate()
	var g=game
	g.testing=true
	root.add_child(g)
	await physics_frame
	g.set_physics_process(false)
	check(g.room=="Home" and g.s.money==500,"new resident")
	visual_tests(g)
	g.use()
	check(g.room=="" and g.pos().distance_to(g.db.sites.Home)<3,"exit apartment")
	var c=g.st.near_car()
	check(c==g.st.cars[0],"starter car in reach")
	g.p.enter(c)
	check(c.status=="stolen" and g.law.level==1,"witness report")
	# Start on the original kerb. Drive east, brake and wait in the sale zone.
	for i in 860:
		var dt=1.0/60
		g.clock+=dt
		g.p.drive(dt,0,1 if i<297 else (-1 if g.p.speed>.4 else 0))
		g.st.tick(dt)
		g.law.tick(dt)
		if not g.p.car: break
		if i==75: check(g.p.speed>5 and g.pos().x> -33,"acceleration and movement")
	check(g.pos().distance_to(g.db.sites.Salvage)<14 and abs(g.p.speed)<.5,"direct drive and brake at Salvage")
	check(g.law.level==0 and g.s.escapes==1,"temporary pursuit")
	g.use()
	var after=g.s.money
	check(after>500 and not g.p.car and c not in g.st.cars,"resale removes car")
	g.st.sell(c)
	check(g.s.money==after,"no duplicate resale")
	g.jobs.accept(g.db.jobs[0])
	g.p.position=g.v3(g.jobs.target())
	g.use()
	check(g.law.level==2 and g.jobs.target()==g.db.sites.Garage,"courier pickup")
	g.p.position=g.v3(g.jobs.target())
	g.use()
	check(g.s.money==after,"cannot cash in during chase")
	for i in 640: g.law.tick(1.0/60)
	g.use()
	check(g.s.money>=2500 and g.s.rep[0]==1 and not g.jobs.busy(),"delivery paid")
	g.economy.buy(0)
	check(g.p.car and g.p.car.status=="owned","buy and deliver")
	g.economy.tune("Engine")
	g.law.alert(5)
	check(g.law.units.size()==7 and g.law.heli.visible,"maximum response")
	g.law.arrest()
	check(g.room=="Prison" and g.s.fleet["0"].impounded,"arrest and impound")
	var old=g.law.sentence
	g.p.position=Vector3(-12,0,719)
	g.use()
	check(g.law.sentence<old,"prison employment")
	g.law.tick(100)
	check(g.room=="" and g.law.level==0,"release")
	g.law.alert(3)
	g.law.arrest()
	for q in [Vector2(0,730),Vector2(12,719),Vector2(0,710)]:
		g.p.position=g.v3(q)
		g.use()
	check(g.room=="" and g.law.level==3,"escape triggers new event")
	g.law.clear()
	g.s.money=8000000
	g.economy.call_car("0")
	check(g.p.car.mods.has("Engine"),"recovery retains tuning")
	g.jobs.start_race("Drag")
	for q in g.db.races.Drag:
		g.p.position=g.v3(Vector2(q[0],q[1]))
		g.jobs.tick(2)
	check(not g.s.records.is_empty(),"race record")
	g.p.leave()
	g.economy.purchase("Salvage")
	g.economy.manage("Salvage","Hire")
	g.economy.tick(121)
	check(g.s.biz.Salvage.revenue>0 and g.s.biz.Salvage.stock==4,"stock and revenue")
	for i in 6: g.s.rep[i]=10
	for j in g.db.jobs+g.progress.offers(g):
		g.jobs.accept(j)
		var payout=g.s.money
		if g.jobs.loan:
			g.p.enter(g.jobs.loan)
		for k in 8:
			if not g.jobs.busy(): break
			g.law.clear()
			g.p.position=g.v3(g.jobs.target())
			if g.jobs.rival:
				g.jobs.rival.hp=0
			g.jobs.tick(5)
			g.use()
		check(not g.jobs.busy() and g.s.money>payout,j[0])
		g.jobs.cancel()
		g.p.leave()
	g.law.clear()
	g.p.position=g.v3(g.activities.ladders[0])
	g.use()
	for i in 80: g.activities.move(.016)
	check(g.p.position.y>=3.2,"ladder traversal")
	g.p.position=g.v3(g.db.sites.Market)
	g.crime()
	check(g.law.level==2,"opportunistic robbery")
	g.law.clear()
	g.p.position=g.v3(g.db.sites.Home)
	g.use()
	check(g.room=="Home","re-enter the flat")
	g.use()
	g.st.tick(.016)
	g.activities.fall(g.st.people[0])
	for k in g.db.races:
		var id=6 if k=="Bike cup" else (3 if k=="Sport championship" else 0)
		if not str(id) in g.s.fleet: g.economy.buy(id)
		else: g.economy.call_car(str(id))
		g.jobs.start_race(k)
		for q in g.db.races[k]:
			g.p.position=g.v3(Vector2(q[0],q[1]))
			g.p.drift=6
			g.jobs.tick(2)
		check(g.s.records.has(k+" / "+g.db.cars[id][1]),k)
		g.p.leave()
		g.law.clear()
	for id in g.ui.apps:
		if id!="Save":
			g.ui.open(id)
			await process_frame
	g.ui.close()
	g.saves.path="user://smoke-test"
	check(g.saves.write(g.s) and g.saves.write(g.s),"rotating save")
	var bad=FileAccess.open(g.saves.path,FileAccess.WRITE)
	bad.store_string("bad")
	bad.close()
	var recovered=g.saves.read()
	check(recovered.get("fleet",{}).get("0",{}).get("mods",{}).has("Engine"),"recover from corrupted primary")
	var second=load("res://London.tscn").instantiate()
	second.testing=true
	second.s.merge(recovered,true)
	root.add_child(second)
	await physics_frame
	second.set_physics_process(false)
	if second.room!="": second.use()
	second.economy.call_car("0")
	check(second.p.car!=null and second.p.car.mods.has("Engine") and second.law.level==0,"new session restores car without pursuit")
	second.queue_free()
	for suffix in ["",".bak"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(g.saves.path+suffix))
	if failures==0: print("SMOKE_PASS")
	g.queue_free()
	await process_frame
	quit(failures)

func visual_tests(g):
	var city=g.city
	var assets=["terrace","estate","works","stucco","wharf","arcade","mansion","shutter","bedsit","face","anorak","bomber","denim","sleeve","trousers","crop","curls","braids","rim"]
	for spec in city.BODIES.values(): assets.append(spec[0])
	var unique={}
	for id in assets:
		var node=city.piece(id,city,city.finish("fffefe"))
		unique[node.mesh]=true
		var arrays=node.mesh.surface_get_arrays(0)
		check(arrays[Mesh.ARRAY_COLOR]!=null and arrays[Mesh.ARRAY_TEX_UV]!=null and node.mesh.get_aabb().size.length()>0,id+" vertex colours, dye channels and bounds")
		node.free()
	check(unique.size()==30,"30 distinct Blender meshes")
	var original=g.s.money
	g.ui.open("Dealers")
	for i in g.db.cars.size():
		g.ui.cursor=i
		g.ui.preview()
		var car=g.ui.viewer.specimen
		var pivots=car.get_node("Axles")
		city.roll(car,.21,.6)
		var front=pivots.get_child(0)
		var rear=pivots.get_child(-1)
		check(pivots.get_child_count()==(2 if g.db.cars[i][1]=="Bike" else 4) and abs(front.rotation.y)>.1 and is_zero_approx(rear.rotation.y) and abs(rear.get_child(0).rotation.x)>.1,g.db.cars[i][0]+" steering and wheel travel")
	g.ui.open("Wardrobe")
	var look=g.s.look.duplicate()
	g.ui.cursor=5
	g.ui.preview()
	check(look==g.s.look and g.s.money==original and g.ui.viewer.specimen.has_node("bomber"),"wardrobe previews do not mutate five-field saves")
	g.ui.run()
	check(g.s.money==original-20 and g.p.avatar.has_node("bomber") and g.s.look.size()==6,"wardrobe purchase equips preview")
	g.s.money=original
	g.s.look=look
	g.p.redress()
	g.ui.close()
	check(g.ui.viewer==null,"dispose preview when closed")
