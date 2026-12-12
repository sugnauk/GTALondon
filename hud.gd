extends Node2D
var g
var viewer
var shown=""
func preview():
	var active=page in ["Dealers","Wardrobe"] or (page=="Workshop" and g.p.car!=null)
	if not active:
		if viewer:
			viewer.queue_free()
			viewer=null
		shown=""
		return
	var key=page+str(cursor)+str(g.s.look)+g.s.coat
	if page=="Workshop": key+=str(g.p.car.mods)
	if shown==key: return
	if not viewer:
		viewer=preload("res://showroom.gd").new()
		add_child(viewer)
	shown=key
	viewer.inspect(g,page,cursor,rows[cursor][0])
var page=""
var cursor=0
var rows=[]
var offset=0
var selection=""
var ink=Color("101c2bef")
var mint=Color("66e2c5")
var gold=Color("ffca65")
var white=Color("f4f4e9")
var muted=Color("9ab0bf")
var red=Color("ff7665")
var apps=["Contracts","Navigation","Dealers","Garage","Underground","Racing","Contacts","Messages","Bank","Property","Business","Reputation","Equipment","Wardrobe","Statistics","Records","Options","Save"]
var font=ThemeDB.fallback_font
var panel=Rect2(804,22,452,680)
func open(id):
	page=id
	cursor=0
	offset=0
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	populate()
	queue_redraw()
func close():
	page=""
	preview()
	queue_redraw()
func add(title,action="",id=null): rows.append([title,action,id])
func populate():
	rows=[]
	var s=g.s
	var db=g.db
	var car=g.p.car
	match page:
		"Phone":
			if g.jobs.busy(): add("Cancel active contract","cancel")
			for app in apps: add(app,"open",app)
		"Contracts":
			if g.jobs.busy(): add("Cancel • "+g.jobs.prompt(),"cancel")
			for j in db.jobs+g.progress.offers(g): add(j[0]+"   "+("Rep "+str(j[4])+" needed" if s.rep[j[1]]<j[4] else "£"+str(j[3])),"brief",j)
		"Brief":
			var j=selection
			add(j[0])
			add(db.factions[j[1]][1]+"  /  "+db.factions[j[1]][0])
			add(" > ".join(j[2]))
			add(j[6]+"   •   "+str(j[8])+"s   •   Heat "+str(j[5]))
			add("Vehicle   "+(db.cars[j[7]][0]+" provided" if j[7]>=0 else "Any or on foot"))
			add("Reputation   %d / %d"%[s.rep[j[1]],j[4]])
			add("Accept    +£%d"%int(j[3]*(1+minf(2,s.rep[j[1]]*.09))),"accept",j)
		"Navigation":
			add("City map","open","Map")
			if g.st.event: add(g.st.event,"pin",g.st.event_at)
			for id in db.sites: add(id+"   •   "+g.city.district(db.sites[id]),"pin",db.sites[id])
		"Contacts","Reputation":
			for i in db.factions.size():
				var f=db.factions[i]
				add(f[1]+"   /   "+f[0]+"    "+str(int(s.rep[i])),"pin",db.sites[f[2]])
				if page=="Reputation": add(g.progress.rank(s.rep[i])+"   /   "+f[2]+"   /   "+db.cars[f[4]][0])
			add("View contract board","open","Contracts")
		"Messages":
			for t in s.messages: add(t)
		"Bank":
			add("Cash     £"+str(int(s.money)))
			add("Savings     £"+str(int(s.cashbox)))
			add("Deposit £500","bank",500)
			add("Withdraw £500","bank",-500)
		"Dealers":
			for i in db.cars.size():
				var v=db.cars[i]
				add(v[0]+"   •   "+v[1]+"    "+("Owned" if str(i) in s.fleet else "£"+str(v[2])),"buy",i)
		"Garage":
			add("Workshop","open","Workshop")
			for key in s.fleet:
				var v=s.fleet[key]
				add("Call "+db.cars[int(key)][0]+("   •   £260 impound" if v.impounded else "   •   %d%%"%v.hp),"call",key)
			add("Browse vehicles","open","Dealers")
		"Workshop":
			if car:
				add("Service + refuel   £120","repair")
				if car.status=="owned":
					add("Boot • "+("retrieve" if car.boot else "store")+" 8 rounds","boot")
					for id in g.economy.tuning: add(id+"   "+("Installed" if car.mods.has(id) and id not in ["Paint","Plate"] else "£160"),"tune",id)
					add("Sell   £%d"%int(db.cars[car.id][2]*.006*car.hp),"sell")
			else: add("Call a car from Garage","open","Garage")
		"Underground":
			add("Wanted   /   "+db.cars[g.demand()][0]+"   +70%")
			if car and car.status=="stolen": add("Current offer   £"+str(g.st.resale(car)))
			add("Mark Salvage","pin",db.sites.Salvage)
			for j in db.jobs:
				if j[6]=="Acquire": add(j[0],"brief",j)
		"Racing":
			add("Use your own car • beat the clock")
			for id in db.races: add(id,"race",id)
			add("Local times","open","Records")
		"Records":
			for key in s.records: add(key+"    %.2fs"%s.records[key])
			add("Enter a race","open","Racing")
		"Property","Business":
			var list=db.property if page=="Property" else db.shops
			for id in list:
				if id in s.biz: add("Manage "+id,"manage",id)
				elif id in s.houses: add("Visit "+id,"pin",db.sites[id])
				else: add("Buy "+id+"    £"+str(list[id]),"asset",id)
			if g.room in s.houses or g.room=="Home":
				add("Store carried equipment","store")
				add("Retrieve stored items","retrieve")
		"Manage":
			var b=s.biz[selection]
			add(selection+"   •   Level "+str(int(b.level)))
			add("Sales £%d    Wages £%d"%[b.revenue,b.cost])
			add("Stock %d    Staff %d"%[b.stock,b.staff])
			add("Hire • £500 then £100 / cycle","biz","Hire")
			add("Stock x8   £280","biz","Stock")
			add("Expand   £%d"%((1+b.level)*1800),"biz","Expand")
			add("Assign first car  "+(db.cars[int(b.car)][0] if b.car!="" else ""),"biz","Assign")
			add("Supply run","brief",db.jobs.back())
		"Equipment":
			add("Armour %d   /   Ammo %d + %d"%[s.armour,s.clip,s.ammo])
			for id in db.gear: add(id+"    "+("Owned" if id in s.items else "£"+str(db.gear[id])),"gear",id)
		"Wardrobe":
			for id in ["Appearance","Hair","Shoes","Shades","Chain","Cut","Jacket"]: add(id+"   •   next   £20","style",id)
		"Statistics":
			add(g.economy.stage()+"   •   £%d earned"%s.earned)
			add("Thefts %d   /   Sold %d"%[s.thefts,s.sales])
			add("Arrests %d   /   Escapes %d"%[s.arrests,s.escapes])
			for id in s.skills: add(id+"    %.1f"%s.skills[id])
			for id in s.done: add(id+"   ×"+str(int(s.done[id])))
		"Options":
			add("Fuel   "+("On" if s.fuel_on else "Off"),"fuel")
			add("Shadows   "+("On" if g.sky.sun.shadow_enabled else "Off"),"shadow")
			add("WASD move / Shift run / Space jump")
			add("F vehicle / E interact / G take till")
			add("C crouch / B block / Q attack / V dodge")
			add("R reload or radio / H horn / L lights")
			add("X surrender / U workshop / M map")
			add("T return home between jobs")
		"Developer":
			for i in 6: add("Wanted "+str(i),"wanted",i)
			add("Spawn civilian","npc")
			add("Cycle weather","sky")
			add("Seed £100k","cash")
			add("Reload nearby blocks","blocks")
			add("Test first contract","accept",db.jobs[0])
	cursor=clampi(cursor,0,maxi(0,rows.size()-1))
	offset=clampi(cursor-10,maxi(0,cursor-10),cursor)
	preview()
func run():
	if rows.is_empty(): return
	var a=rows[cursor]
	var id=a[2]
	var s=g.s
	var car=g.p.car
	if g.law.sentence>0 and a[1] not in ["open","shadow","fuel"]: return g.say("Unavailable inside")
	match a[1]:
		"open":
			if id=="Save":
				g.say("Saving progress")
				g.save()
				close()
			else: open(id)
			return
		"pin":
			g.waypoint=id
			close()
		"brief":
			selection=id
			open("Brief")
			cursor=6
		"accept": g.jobs.accept(id)
		"cancel": g.jobs.cancel()
		"race": g.jobs.start_race(id)
		"buy": g.economy.buy(id)
		"call": g.economy.call_car(id)
		"sell":
			if not g.sentence_locked() and not g.jobs.busy(): g.st.sell(car)
		"repair":
			if g.spend(120,"Service"):
				car.hp=100
				car.fuel=100
		"boot":
			if car.boot:
				s.ammo+=car.boot
				car.boot=0
			elif s.ammo>=8:
				car.boot=8
				s.ammo-=8
		"bank":
			if s.money>=id and s.cashbox>=-id:
				s.money-=id
				s.cashbox+=id
		"asset": g.economy.purchase(id)
		"manage":
			selection=id
			open("Manage")
		"store":
			s.stored.merge(s.items,true)
			s.items={}
		"retrieve":
			s.items.merge(s.stored,true)
			s.stored={}
		"biz": g.economy.manage(selection,id)
		"gear": g.economy.equip(id)
		"tune": g.economy.tune(id)
		"style":
			if g.spend(20,id):
				var i=["Appearance","Hair","Shoes","Shades","Chain","Cut","Jacket"].find(id)
				var change=viewer.next_look(g,i)
				s.coat=change[0]
				s.look=change[1]
				g.p.redress()
		"fuel": s.fuel_on=not s.fuel_on
		"shadow":
			g.sky.sun.shadow_enabled=not g.sky.sun.shadow_enabled
			s.shadow_mode=g.sky.sun.shadow_enabled
		"wanted": g.law.alert(id)
		"npc": g.st.foot(g.pos()+Vector2(2,0))
		"sky": g.sky.weather=(g.sky.weather+1)%4
		"cash": g.pay(100000,"Debug")
		"blocks":
			for node in g.city.chunks.values(): node.queue_free()
			g.city.chunks.clear()
			g.city.stream(g.pos())
	if page!="": populate()
	g.save()
func input_event(e,k):
	if k in [KEY_ESCAPE,KEY_LEFT,KEY_BACKSPACE]:
		if page=="Phone" or page=="Map": close()
		else: open("Phone")
	elif k in [KEY_P,KEY_TAB,KEY_M]: close()
	elif page=="Map":
		if e is InputEventMouseButton and e.button_index==1:
			var point=(get_local_mouse_position()-Vector2(620,360))/.64
			if point.abs().x<500 and point.abs().y<500:
				for q in g.db.sites.values():
					if point.distance_to(q)<15: point=q
				g.waypoint=point
				close()
	elif k in [KEY_ENTER,KEY_E,KEY_RIGHT,KEY_SPACE]: run()
	elif k in [KEY_UP,KEY_DOWN] or e is InputEventMouseButton:
		var move=-1 if k==KEY_UP else 1
		if e is InputEventMouseButton:
			if e.button_index==1:
				var pt=get_local_mouse_position()
				if not panel.has_point(pt): close()
				elif pt.y<100: open("Phone")
				elif pt.y<605:
					var idx=offset+int((pt.y-100)/46)
					if idx<rows.size():
						cursor=idx
						run()
				queue_redraw()
				return
			move=-1 if e.button_index==4 else 1
		cursor=wrapi(cursor+move,0,maxi(1,rows.size()))
		offset=clampi(offset,maxi(0,cursor-10),cursor)
		preview()
	queue_redraw()
func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)
func txt(x,y,t,size=18,c=Color.WHITE,width=-1):
	draw_string(font,Vector2(x,y),str(t),HORIZONTAL_ALIGNMENT_LEFT,width,size,c)
func radar(big):
	var center=Vector2(620,360) if big else Vector2(125,595)
	var r=320 if big else 97
	var scale_map=.64 if big else .79
	var origin=Vector2.ZERO if big else g.pos()
	var base=center-origin*scale_map
	var bounds=Rect2(center-Vector2.ONE*r,Vector2.ONE*r*2)
	draw_rect(bounds,Color("152736"))
	var water=Rect2(base-Vector2(500,25)*scale_map,Vector2(1000,50)*scale_map)
	draw_rect(water.intersection(bounds),Color("246185"))
	for x in g.city.X:
		var xx=base.x+x*scale_map
		if abs(xx-center.x)<r:
			for sign2 in [-1,1]:
				var yy=clampf(base.y+sign2*(0 if x in g.city.BRIDGES else 36)*scale_map,center.y-r,center.y+r)
				draw_line(Vector2(xx,yy),Vector2(xx,center.y+sign2*r),Color("465c6a"),6)
	for z in g.city.Z:
		var yy=base.y+z*scale_map
		if abs(yy-center.y)<r: draw_line(Vector2(center.x-r,yy),Vector2(center.x+r,yy),Color("536572"),6)
	for id in g.db.sites:
		var q=base+g.db.sites[id]*scale_map
		if not bounds.has_point(q): continue
		draw_circle(q,4,mint if id in g.db.shops else white)
		if big and id in ["Home","Garage","Salvage","Quay","Wharf","Bank","Park","Villa","Gate","Neon","Market","Cabs","Station","Circuit","Arches","Brixton","Manor","Hotel","Penthouse","Crown"]:
			txt(q.x-12,q.y+(-8 if id not in ["Brixton","Home","Wharf"] else 18),id,14)
	for u in g.law.units:
		var q=base+g.flat(u.body.position)*scale_map
		if bounds.has_point(q): draw_circle(q,5,red)
	if g.st.event:
		var q=base+g.st.event_at*scale_map
		if bounds.has_point(q): draw_circle(q,6,red)
	if g.target()!=null:
		var q=base+g.target()*scale_map
		q=q.clamp(bounds.position+Vector2.ONE*5,bounds.end-Vector2.ONE*5)
		draw_line(base+g.pos()*scale_map,q,gold,.95)
		draw_circle(q,6,gold)
	var me=base+g.pos()*scale_map
	var forward=Vector2.UP.rotated(-g.p.yaw)
	draw_circle(me,7,mint)
	draw_line(me,me+forward*15,mint,4)
	draw_rect(bounds,muted,false,1)
	txt(center.x+r-19,center.y-r+18,"N",13)
func _draw():
	if not g: return
	var p=g.p
	var s=g.s
	var place=g.city.district(g.pos()) if g.room=="" else g.room
	box(26,24,298,80,ink)
	box(26,24,5,80,mint)
	txt(46,50,"THE BIG SMOKE     /     "+("%02d.%02d"%[g.sky.hour,fmod(g.sky.hour,1)*60]),15,mint)
	txt(46,85,place,24,white)
	box(1010,24,244,80,ink)
	txt(1028,56,"£ %s"%int(s.money),24,white)
	txt(1028,84,g.economy.stage()+"   /   "+g.sky.names[g.sky.weather],15,muted)
	if g.law.level:
		box(895,114,359,64,ink)
		txt(913,139,"WANTED    "+str(g.law.level)+"  /  5",20,red)
		for i in 5:
			var star=PackedVector2Array()
			for j in 10: star.append(Vector2(1090+i*26,132)+Vector2.UP.rotated(j*PI/5)*(10 if j%2==0 else 4.6))
			draw_colored_polygon(star,gold if i<g.law.level else muted)
		txt(913,164,("Search   %.1fs"%(6+2*g.law.level-g.law.search)) if g.law.search>0 else "In sight   /   X  Surrender",16)
		box(895,175,359*g.law.caught/2.6,3,red)
	if g.room=="": radar(false)
	box(28,695,194,6,ink)
	box(28,695,194*g.hp/100,6,red)
	box(28,684,194*p.stamina/100,5,mint)
	if g.room!="": txt(28,672,"HEALTH   /   STAMINA",14)
	var prompt="P  Phone     M  Map     Click to look"
	if g.room!="": prompt="E  Leave "+place+"    /    P  Phone"
	elif p.car:
		prompt="F  Exit     Space  Drift     R  Radio     U  Workshop"
		if g.pos().distance_to(g.db.sites.Salvage)<14 and p.car.status=="stolen": prompt="E  Sell at Salvage   £"+str(g.st.resale(p.car))
		box(1007,577,246,116,ink)
		txt(1024,616,"%03d"%int(abs(p.speed)*2.237),32,mint)
		txt(1105,614,"MPH     "+("R" if p.speed<0 else "D"+str(1+int(p.speed/10))),17)
		txt(1024,649,g.db.cars[p.car.id][0]+"   /   "+p.car.status,17)
		txt(1024,678,"Body %d%%"%p.car.hp+("   Fuel %d%%"%p.car.fuel if s.fuel_on else ""),16,muted)
	elif g.st.near_car(): prompt="F  Enter "+g.db.cars[g.st.near_car().id][0]+"     /     P  Phone"
	elif g.nearest()!="": prompt="E  "+g.nearest()+"     /     P  Phone     M  Map"
	if g.law.sentence>0: prompt="E  Interact    /    Sentence %ds    /    Exit £500"%ceil(g.law.sentence)
	elif not g.jobs.active.is_empty() and g.room=="" and g.pos().distance_to(g.target())<13: prompt="E  Complete objective     /     F  Vehicle"
	box(354,641,572,48,ink)
	txt(378,672,prompt,18,white)
	if g.target()!=null:
		var title=g.jobs.prompt() if g.jobs.busy() else ("Salvage" if g.waypoint==g.db.sites.Salvage else "Waypoint")
		box(336,24,658,55,ink)
		txt(351,58,title+"    %dm"%g.pos().distance_to(g.target()),17,gold,630)
		var q=g.v3(g.target())+Vector3.UP*6
		if not p.camera.is_position_behind(q):
			var point=p.camera.unproject_position(q)
			draw_circle(point,8,gold)
	if g.jobs.busy() and not g.jobs.active.is_empty() and g.jobs.active.items>0:
		txt(349,101,"Cargo  ×%d"%g.jobs.active.items,16,gold)
	if g.timeout>g.clock:
		box(354,581,572,42,ink)
		txt(373,608,g.message,17,gold,540)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not p.car:
		draw_circle(Vector2(640,360),3,white)
		txt(690,370,"%d / %d"%[s.clip,s.ammo])
	if page=="": return
	if page=="Map":
		box(0,0,1280,720,ink)
		radar(true)
		txt(34,68,"LONDON",33,mint)
		txt(34,101,"Click to pin   /   M  Close",17)
		txt(34,140,"Gold   •   Destination",17,gold)
		txt(34,169,"Green   •   Business",17,mint)
		txt(34,198,"Red   •   Incident or police",17,red)
		if g.st.event: txt(34,239,g.st.event,17)
		return
	if viewer:
		box(0,0,1280,720,Color("101b29"))
		draw_texture(viewer.get_texture(),Vector2(24,90))
		txt(37,48,"THE BIG SMOKE    /    "+page.to_upper(),15,mint)
		txt(37,80,viewer.title,26,white)
		txt(378,78,viewer.caption,17,gold,400)
		txt(37,661,"A / D    Rotate        W / S    Zoom",17,mint)
		if g.timeout>g.clock: txt(37,692,g.message,16,muted,730)
	draw_rect(panel,Color("0d1827fc"))
	draw_rect(panel,mint,false,2)
	txt(826,59,"‹   "+page.to_upper(),24,mint)
	txt(826,87,"£%d    /    %d of %d"%[s.money,cursor+1,rows.size()],15,muted)
	for i in range(offset,mini(offset+11,rows.size())):
		var y=100+(i-offset)*46
		if i==cursor: box(818,y,423,44,mint)
		txt(834,y+29,rows[i][0],17,ink if i==cursor else white,393)
	txt(824,642,"Up / Down    Enter  Select    Left  Back    P  Close",15,muted)
	txt(824,675,"B S    /    L O N D O N                         "+g.sky.names[g.sky.weather],15,mint)
