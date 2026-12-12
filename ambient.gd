extends Node
# Nearby lamps are pooled. Shop visitors temporarily leave the pedestrian pool.
var g
var lamps=[]
var visitors=[]
var timer=0.0
var night=false
var mist
var roadblocks=[]
var emergency=[]
func setup(game):
	g=game
	for i in 5:
		var light=OmniLight3D.new()
		light.omni_range=11
		light.light_color=Color("ffb968")
		light.light_energy=2.6
		add_child(light)
		lamps.append(light)
	mist=Node3D.new()
	g.add_child(mist)
	for z in g.city.Z:
		for i in range(-460,461,22):
			var x=i+randf_range(-4,4)
			for j in 4:
				g.city.b(x+randf_range(-.5,.5),.063,z+randf_range(-4,4),randf_range(.4,2.6),.01,.095,"69697a" if j else "b4906c")
	g.city.flush(mist)
	for id in ["Market","Garage","Crown","Neon","Hotel","Quay","Motors"]:
		var a=g.st.foot(g.db.sites[id],"425c69","Visitor")
		visitors.append([a,id,randf()*27])
func event(name,p):
	for b in roadblocks: b.queue_free()
	roadblocks=[]
	for c in emergency:
		if c in g.st.cars and c.status=="event": g.st.remove(c)
	emergency=[]
	if name=="Chase":
		for i in 2:
			var c=g.st.spawn(11 if i else 16,p-Vector2(i*12,6.5),"event")
			c.route=[Vector2(480,p.y-6.5),Vector2(480,p.y+114),Vector2(-480,p.y+114),Vector2(-480,p.y-6.5)]
			emergency.append(c)
	if name in ["Closure","Collision"]:
		var body=StaticBody3D.new()
		g.add_child(body)
		roadblocks.append(body)
		body.position=g.v3(p)
		for j in 7:
			g.city.b(0,.49,-j*.6,.64,.98,.53,"e76832" if j%2 else "e7e3cf")
		g.city.flush(body)
		var col=CollisionShape3D.new()
		col.shape=BoxShape3D.new()
		col.position=Vector3(0,.47,-1.8)
		col.shape.size=Vector3(.63,1,4)
		body.add_child(col)
		if name=="Collision":
			for i in 2:
				var c=g.st.spawn(2+i,p+Vector2(3+i*3,-2),"event",{},.97*i)
				c.node.get_node("Dent").show()
				emergency.append(c)
func tick(dt):
	timer-=dt
	if timer<0:
		timer=.45
		night=g.sky.hour<7 or g.sky.hour>18
		mist.visible=g.sky.wet and g.room==""
		var z=g.city.Z[g.closest(g.city.Z,g.pos().y)]
		for i in lamps.size():
			var light=lamps[i]
			light.visible=g.room=="" and (night or g.sky.wet)
			if light.visible: light.position=Vector3(snappedf(g.pos().x,26)+(i-2)*26,5,z+(6 if i%2 else -6))
		if g.st.event=="" and (not roadblocks.is_empty() or not emergency.is_empty()): event("",Vector2.ZERO)
	for v in visitors:
		var a=v[0]
		var base=g.db.sites[v[1]]
		if g.pos().distance_to(base)>85: continue
		var t=fmod(g.clock+v[2],32)
		var side=1 if int(base.y)-9 in g.city.Z else -1
		var n=a.node
		if a.hp<=0 or a.panic>0: continue
		n.visible=t<24
		if t<24:
			var d=minf(t,24-t)
			n.position=g.v3(base+Vector2(0,(1.15-d*1.55)*side))
			n.rotation.y=0 if (t<12)==(side==1) else PI
			g.city.animate(n,g.clock*6,.5)
