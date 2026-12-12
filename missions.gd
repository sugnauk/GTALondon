extends Node
var g
var pace=preload("res://racing.gd").new()
func _ready(): add_child(pace)
var active={}
var race=""
var route=[]
var elapsed=0.0
var score=0.0
var started=false
var rival=null
var hold=0.0
var loan=null
var car_id=-1
var exclusive=""
func accept(j):
	if busy() or g.room=="Prison": return g.say("Finish or cancel your job first")
	if g.s.rep[j[1]]<j[4]: return g.say("Need reputation "+str(j[4]))
	if j[6]=="Stock" and g.s.biz.is_empty(): return g.say("Buy a business first")
	active={"title":j[0],"f":j[1],"pay":j[3],"heat":j[5],"mode":j[6],"car":j[7],"limit":j[8],"items":0}
	for id in j[2]:
		route.append(id if id!="?" else (g.s.biz.keys().pick_random() if j[6]=="Stock" else ["Crown","Park","Quay","Studio","Neon"].pick_random()))
	if j[7]>=0:
		if j[6]=="Acquire":
			loan=g.st.spawn(j[7],Vector2(55,266))
			route.push_front("Target")
		else:
			var point=g.db.sites[route.front()]
			loan=g.st.spawn(j[7],Vector2(point.x,g.city.Z[g.closest(g.city.Z,point.y)]+4),"loan")
	g.ui.close()
	g.say(g.db.factions[j[1]][1]+" • "+j[0]+" accepted")
	g.audio.speak("You're on. Follow the marker.")
func busy(): return not active.is_empty() or race!=""
func target():
	if route.is_empty(): return null
	if race!="": return Vector2(route[0][0],route[0][1])
	if route[0]=="Target": return g.flat(loan.node.position)
	return g.db.sites[route[0]]
func prompt():
	if race!="": return race+"  •  "+("Start here" if not started else "%.1f / %ds   •   %d gates"%[elapsed,pace.limit,route.size()])+("   Drift %d / 30"%score if race=="Drift" else "")
	if active.is_empty(): return ""
	var car="  /  "+g.db.cars[active.car][0] if active.car>=0 else ""
	return "%s   •   %s%s   •   %ds"%[active.title,route[0],car,active.limit-elapsed]
func interact():
	if active.is_empty() or g.pos().distance_to(target())>13: return false
	if active.car>=0 and (not g.p.car or g.p.car.id!=active.car):
		g.say("Enter the "+g.db.cars[active.car][0]+" with F")
		return true
	if active.mode=="Acquire" and g.p.car.status!="stolen":
		g.say("Requires a stolen vehicle")
		return true
	if rival and rival.hp>0 and active.mode in ["Fight","Protect"]:
		g.say("Repel the rival • left click or Q")
		return true
	if hold>0:
		g.say("Hold position • %ds"%ceil(hold))
		return true
	if route.size()==1 and g.law.level>0:
		g.say("Lose the police before handing over")
		return true
	route.pop_front()
	if route.is_empty():
		if active.mode=="Acquire":
			if g.p.car==loan: loan=null
			g.st.remove(g.p.car)
		if active.mode=="Stock": g.s.biz[exclusive].stock=10
		var f=active.f
		var reward=int(active.pay*(1+minf(2,g.s.rep[f]*.09)))
		g.s.rep[f]+=1
		finish(reward,active.title)
	else:
		active.items+=1
		if active.mode=="Stock": exclusive=route.back()
		if active.mode=="Passengers" and g.p.car and not g.p.car.node.has_node("Passenger"):
			var person=g.city.person("3d6051")
			person.name="Passenger"
			g.p.car.node.add_child(person)
			person.position=Vector3(-.43,.25,.23)
			person.scale=Vector3(.78,.78,.78)
		if active.heat and (active.items==1 or active.mode=="Heist"):
			g.law.report(active.heat,true)
		if (active.mode in ["Protect","Fight","Retrieve"] or (active.heat>=3 and randf()<.34)) and not rival:
			var foe=g.db.factions[g.progress.ENEMIES[active.f]]
			rival=g.st.foot(target()+Vector2(5,0),foe[3],"Rival")
			g.city.sign3(rival.node,foe[0],Vector3.UP*2.3,0,.007).billboard=BaseMaterial3D.BILLBOARD_ENABLED
		if active.mode in ["Heist","Investigate","Repair","Recovery","Protect"]: hold=4
		g.say(active.mode+" • next stop "+route.front())
	return true
func start_race(id):
	if busy(): return g.say("Finish the current job first")
	if not g.p.car or g.p.car.status!="owned": return g.say("Enter your own vehicle first")
	var kind=g.db.cars[g.p.car.id][1]
	if (id=="Bike cup" and kind!="Bike") or (id=="Sport championship" and kind!="Sport"): return g.say("Wrong vehicle class")
	race=id
	car_id=g.p.car.id
	route=g.db.races[id].duplicate(true)
	pace.configure(g,id,route)
	g.ui.close()
func tick(dt):
	if not busy() or g.room!="": return
	var distance=g.pos().distance_to(target())
	if race!="":
		if not g.p.car or g.p.car.id!=car_id:
			cancel()
			return
		if started:
			elapsed+=dt
			pace.tick(dt)
			if elapsed>pace.limit:
				g.say("Time expired")
				cancel()
				return
			if g.p.drift>4: score+=dt*g.p.drift
		if distance<12:
			if not started and race=="Street • illegal": g.law.report(2,true)
			started=true
			route.pop_front()
			g.audio.beep(700)
			if route.is_empty():
				var limit=pace.limit
				if (pace.ghost and pace.path.is_empty()) or elapsed>limit or (race=="Drift" and score<30):
					g.say("Missed race target")
					cancel()
					return
				var key=race+" / "+g.db.cars[car_id][1]
				g.s.records[key]=minf(g.s.records.get(key,9999),elapsed)
				g.s.rep[2]+=1
				g.p.car.mods.Plate="ACE "+str(g.s.rep[2])
				finish(int(3200+limit*60),race)
		return
	elapsed+=dt
	if hold>0 and distance<13: hold=maxf(0,hold-dt)
	if elapsed>active.limit:
		g.say("Contract expired")
		cancel()
func finish(cash,title):
	g.pay(cash,title)
	g.s.done[title]=g.s.done.get(title,0)+1
	cancel()
	g.save()
func cancel():
	pace.reset()
	if g.p.car and g.p.car.node.has_node("Passenger"): g.p.car.node.get_node("Passenger").queue_free()
	if loan and is_instance_valid(loan.node) and loan in g.st.cars: g.st.remove(loan)
	if rival:
		g.st.people.erase(rival)
		rival.node.queue_free()
	active={}
	route=[]
	race=""
	loan=null
	rival=null
	started=false
	elapsed=0
	hold=0
	score=0
	g.waypoint=null
