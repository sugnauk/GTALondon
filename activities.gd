extends Node
# Local interactive set pieces streamed with the player.
var g
var ladders=[]
var climbing=false
var climb_at
var benches=[]
var people=[]
var decor
var ragdolls=[]
var tick_time=0.0
func setup(game):
	g=game
	var c=g.city
	for x in [-118,65,205,360]:
		for z in [150,380,-160]:
			var point=Vector2(x,z-10)
			ladders.append(point)
			c.b(x,3,z-13,5,.4,5,"3b424c")
			c.solid(Vector3(x,3,z-13),Vector3(5,.4,5))
			for i in [-1,1]:
				c.b(x+i*.52,1.7,z-10.5,.093,3.4,.096,"d39b38")
				c.b(x+i*2,1.45,z-11,.22,2.9,.22,"2b3a47")
			for i in 10: c.b(x, .15+i*.32,z-10.5,1,.062,.063,"f8d055")
			benches.append(Vector2(x+4,z+7))
			for i in [-1,1]: c.b(x+4+i*.79,.25,z+7,.1,.5,.49,"21313a")
			for i in 4:
				c.b(x+4,.49,z+6.76+i*.16,2.06,.07,.134,"7e5041")
				c.b(x+4,.58+i*.13,z+7.28,2,.09,.09,"a46c49")
			c.solid(Vector3(x+4,.48,z+7),Vector3(2,.96,.65))
	c.flush(c)
	for q in [Vector2(0,-39),Vector2(302,36),Vector2(-332,-36)]:
		var lamp=OmniLight3D.new()
		add_child(lamp)
		lamp.position=g.v3(q)+Vector3.UP*4
		lamp.light_color=Color("ffb96a")
		lamp.omni_range=13
		lamp.light_energy=3
	for pair in [["Station","PC Noor"],["Motors","Alf"],["Garage","June"],["Circuit","Dee"],["Hotel","Rae"]]:
		var a=g.st.foot(g.db.sites[pair[0]]+Vector2(-2,0),"304d62",pair[1])
		c.sign3(a.node,pair[1],Vector3.UP*2.2,0,.007).billboard=BaseMaterial3D.BILLBOARD_ENABLED
func ladder():
	if g.room!="" or g.p.car: return false
	for q in ladders:
		if g.pos().distance_to(q)<1.5:
			climbing=true
			climb_at=q
			return true
	return false
func move(dt):
	if not climbing: return false
	var p=g.p
	p.velocity=Vector3.ZERO
	p.position=p.position.move_toward(g.v3(climb_at)+Vector3.UP*3.4,3*dt)
	p.avatar.rotation.y=0
	g.city.animate(p.avatar,g.clock*9,.86)
	if p.position.y>3.32:
		p.position.z-=1.27
		climbing=false
	return true
func vault(dir):
	for q in benches:
		if g.pos().distance_to(q)<1.7 and dir.dot(g.v3(q-g.pos()))>0:
			g.p.velocity.y=7.6
			g.p.dodge=.23
			return
func decorate(id):
	if decor: decor.queue_free()
	decor=Node3D.new()
	add_child(decor)
	var c=g.city
	if id=="" or id=="Prison": return
	if id in g.db.shops or id in ["Jewels","Bank","Station","Hospital"]:
		for i in range(-4,5,2):
			c.b(i,.49,646,1.95,1,1,"233542")
			c.b(i,1.04,646,2,.12,1.06,"dba978")
			for j in 4: c.b(i+j*.31-.5,1.29,646,.24,.36,.27,["cb5752","ddc67b","55896d","4b6576"][j])
		c.b(0,2.24,643.5,4,.85,.11,"273853")
		c.sign3(decor,id.to_upper(),Vector3(0,2.22,643.65),0,.015)
		var clerk=c.person("26556b")
		decor.add_child(clerk)
		clerk.position=Vector3(1,0,645)
		clerk.rotation.y=PI
	else:
		c.b(3,.32,654,3,.64,3.4,"384656")
		c.b(3,.73,654,3.04,.21,3.42,"f3dec1")
		c.b(3,.94,653.94,3.07,.22,2.36,"51677d")
		c.b(3,.95,655.4,2.45,.21,.49,"fdf2d5")
		c.b(-4,1.12,644,.62,2.2,.58,"654534")
		c.b(-4,2.2,644,1.56,1.34,1.3,"3b7760")
	c.flush(decor)
func fall(a):
	# Limited joint ragdoll with independent limbs and passive collision.
	var group=Node3D.new()
	add_child(group)
	group.position=a.node.position
	var torso
	for i in 5:
		var body=RigidBody3D.new()
		group.add_child(body)
		body.collision_layer=8
		body.collision_mask=1
		var s=-1 if i%2 else 1
		body.position=Vector3(0,1.22,0) if i==0 else Vector3(s*(.36 if i<3 else .14),1.12 if i<3 else .44,0)
		var size=Vector3(.5,.92,.35) if i==0 else Vector3(.2,.69,.23)
		var shape=CollisionShape3D.new()
		shape.shape=BoxShape3D.new()
		shape.shape.size=size
		body.add_child(shape)
		g.city.part(body,"Piece",Vector3.ZERO,size,"30364c" if i>2 else "943d43")
		if i==0:
			torso=body
			g.city.part(body,"Head",Vector3.UP*.53,Vector3(.33,.38,.34),"ae7655")
		else:
			var joint=PinJoint3D.new()
			group.add_child(joint)
			joint.position=body.position+Vector3.UP*.28
			joint.node_a=joint.get_path_to(torso)
			joint.node_b=joint.get_path_to(body)
		body.linear_velocity=Vector3(.9,.8,-2)
	ragdolls.append([group,g.clock+9])
func tick(dt):
	if not ragdolls.is_empty() and g.clock>ragdolls[0][1]:
		ragdolls.pop_front()[0].queue_free()
	tick_time-=dt
	if tick_time<=0:
		tick_time=randf_range(19,43)
		if g.room in ["Crown","Bistro","Market","Neon"]: g.audio.speak("Evening. What can I get you?")
		elif g.room=="" and g.law.level==0: g.audio.speak(["Mind the gap please.","Morning mate.","Is that the bus to the market?"].pick_random())
