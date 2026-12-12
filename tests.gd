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
	g.use()
	check(g.room=="" and g.pos().distance_to(g.db.sites.Home)<3,"exit apartment")
	var c=g.st.cars[0]
	g.p.position=c.node.position
	g.p.enter(c)
	check(c.status=="stolen" and g.law.level==1,"witness report")
	for i in 75: g.p.drive(1.0/60,0,1)
	check(g.p.speed>5 and g.pos().x> -33,"acceleration and movement")
	g.p.position=g.v3(g.db.sites.Salvage)
	for i in 550: g.law.tick(1.0/60)
	check(g.law.level==0 and g.s.escapes==1,"temporary pursuit")
	g.use()
	var after=g.s.money
	check(after>500 and not g.p.car and c not in g.st.cars,"resale removes car")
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
	for j in g.db.jobs:
		g.jobs.accept(j)
		check(g.jobs.target()!=null,j[0])
		g.jobs.cancel()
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
	for suffix in ["",".bak"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(g.saves.path+suffix))
	if failures==0: print("SMOKE_PASS")
	g.queue_free()
	await process_frame
	quit(failures)
