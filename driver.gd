extends CharacterBody3D
var g
var avatar
var camera=Camera3D.new()
var shape=CollisionShape3D.new()
var yaw=0.0
var pitch=.28
var car=null
var speed=0.0
var steer=0.0
var stamina=100.0
var step=0.0
var crouch=false
var hit=0.0
var dodge=0.0
var swimming=false
var look_time=0.0
var drift=0.0
var lamp=SpotLight3D.new()
var jump=false
var door=0.0
func setup(game):
	g=game
	collision_layer=2
	add_child(shape)
	resize()
	redress()
	g.add_child(camera)
	camera.far=340
	camera.near=.07
	camera.current=true
	g.add_child(lamp)
	lamp.spot_range=30
	lamp.spot_angle=35
	lamp.light_energy=5
	lamp.visible=false

func resize():
	var s=BoxShape3D.new()
	s.size=Vector3(.55,1.67,.55)
	if car:
		s.size=Vector3(1.75,1.29,3.58)
		if car.id in [6,19]: s.size=Vector3(.6,1.2,1.9)
		if car.id==10: s.size=Vector3(2,3.65,7.2)
	shape.shape=s
	shape.position.y=s.size.y*.5+.01

func redress():
	if avatar: avatar.queue_free()
	avatar=g.city.person(g.s.coat,g.s.look)
	g.city.model("satchel",avatar,Vector3.ZERO)
	add_child(avatar)
	avatar.visible=car==null or car.id in [6,19]

func enter(c):
	car=c
	c.route=[]
	position=c.node.position+Vector3.UP*.1
	rotation.y=c.node.rotation.y
	yaw=rotation.y
	door=.45
	speed=0
	velocity=Vector3.ZERO
	avatar.visible=c.id in [6,19]
	resize()
	lamp.visible=true
	if c.status=="street":
		c.status="stolen"
		g.s.thefts+=1
		g.mark("Salvage")
		g.law.report(1 if g.db.cars[c.id][2]<30000 else 3)
		g.say("Taken • sell at Salvage when the search ends")
	elif c.status=="owned":
		g.say("Your "+g.db.cars[c.id][0]+" • U to customise")

func leave():
	if not car: return
	if car.node.has_node("Door"): car.node.get_node("Door").rotation.y=0
	car=null
	resize()
	speed=0
	velocity=Vector3.ZERO
	avatar.visible=true
	avatar.position=Vector3.ZERO
	lamp.visible=false
	for i in [1,-1]:
		var offset=transform.basis.x*i*1.7
		if not test_move(transform,offset):
			position+=offset
			break
	rotation.y=0

func axis(negative,positive,stick):
	var joy=Input.get_joy_axis(0,stick)
	return clampf(int(Input.is_key_pressed(positive))-int(Input.is_key_pressed(negative))+(joy if abs(joy)>.18 else 0.0),-1,1)

func tick(dt):
	var x=axis(KEY_A,KEY_D,JOY_AXIS_LEFT_X)
	var z=axis(KEY_W,KEY_S,JOY_AXIS_LEFT_Y)
	var pan=axis(KEY_LEFT,KEY_RIGHT,JOY_AXIS_RIGHT_X)
	if pan: look_time=1
	yaw-=pan*dt*2.6
	pitch=clampf(pitch+axis(KEY_UP,KEY_DOWN,JOY_AXIS_RIGHT_Y)*dt,-.12,1.12)
	look_time-=dt
	hit=maxf(0,hit-dt)
	dodge=maxf(0,dodge-dt)
	if g.activities.move(dt):
		view(dt)
		return
	if car: drive(dt,x,-z)
	else: walk(dt,x,z)
	jump=false
	position.x=clampf(position.x,-495,495)
	if g.room=="": position.z=clampf(position.z,-495,495)
	view(dt)

func walk(dt,x,z):
	var dir=Vector3(x,0,z).limit_length().rotated(Vector3.UP,yaw)
	crouch=Input.is_key_pressed(KEY_C) or Input.is_joy_button_pressed(0,JOY_BUTTON_LEFT_SHOULDER)
	var sprint=(Input.is_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0,JOY_BUTTON_RIGHT_SHOULDER)) and stamina>1 and dir.length()>.2
	var pace=2.3 if swimming or crouch else (8.7 if sprint else 4.7)
	if dodge>0: pace=13
	stamina=clampf(stamina+dt*(-12 if sprint else 9),0,100)
	if sprint: g.skill("Stamina",dt)
	if crouch: g.skill("Stealth",dt)
	velocity.x=dir.x*pace
	velocity.z=dir.z*pace
	velocity.y-=20*dt
	if is_on_floor() and jump:
		velocity.y=7.2
		g.activities.vault(dir)
	move_and_slide()
	swimming=abs(position.z)<25 and abs(position.x)>6 and abs(position.x+330)>6 and abs(position.x-300)>6
	avatar.position.y=-.95 if swimming else 0.0
	avatar.scale.y=.62 if crouch else 1.0
	shape.shape.size.y=1.05 if crouch else 1.67
	shape.position.y=shape.shape.size.y*.5+.01
	avatar.rotation.x=-.7 if swimming or dodge>0 else 0.0
	if dir.length()>.1:
		avatar.rotation.y=lerp_angle(avatar.rotation.y,atan2(-dir.x,-dir.z),dt*14)
		step+=dt*pace*1.86
	g.city.animate(avatar,step,dir.length()*.65,hit*5)

func drive(dt,x,gas):
	var data=g.db.cars[car.id]
	var mods=car.mods
	var old=speed
	var brake=Input.is_key_pressed(KEY_SPACE) or Input.is_joy_button_pressed(0,JOY_BUTTON_A)
	var max_speed=data[3]*(1.13 if mods.has("Transmission") else 1.0)*(.36+.0064*car.hp)
	var accel=data[4]*(1.25 if mods.has("Engine") else 1.0)
	if g.s.fuel_on:
		car.fuel=maxf(0,car.fuel-abs(speed)*dt*.003)
		if car.fuel<=0: gas=0
	if gas*speed<0: accel=27 if mods.has("Brakes") else 18
	speed=move_toward(speed,gas*max_speed*(.33 if gas<0 else 1.0),dt*(accel if gas else 3.8))
	if brake: speed=move_toward(speed,0,dt*10)
	steer=move_toward(steer,x,dt*4)
	rotation.y-=steer*dt*data[5]*clampf(speed/5,-1,1)*(1.55 if brake else 1.0)/(1+abs(speed)*.023)
	var grip=(12 if mods.has("Tyres") else 8)*(.68 if g.sky.wet else 1.0)
	velocity=velocity.lerp(-transform.basis.z*speed,minf(1,dt*(1.95 if brake else grip)))
	velocity.y=-1
	if abs(speed)>5: g.skill("Driving",dt)
	drift=abs(velocity.dot(transform.basis.x))
	move_and_slide()
	for i in get_slide_collision_count():
		if abs(get_slide_collision(i).get_normal().y)<.5 and abs(speed)>4:
			crash()
			break
	if abs(position.z)<24 and minf(abs(position.x),minf(abs(position.x+330),abs(position.x-300)))>6:
		position.z=signf(position.z)*29
		speed=0
		car.hp=maxf(0,car.hp-25)
		g.say("Recovered from the Thames")
	if look_time<0: yaw=lerp_angle(yaw,rotation.y,dt*5)
	var n=car.node
	g.city.roll(n,speed*dt,steer)
	n.position=position
	n.rotation=Vector3(clampf((speed-old)*.12,-.09,.09),rotation.y,-steer*speed*(.002 if mods.has("Suspension") else .005))
	n.position.y+=sin(g.clock*14)*minf(.022,abs(speed)*.001)
	if mods.has("Suspension"): n.position.y-=.08
	n.get_node("Stop").visible=brake or gas*speed<0
	n.get_node("Dent").visible=car.hp<70
	door=maxf(0,door-dt)
	if n.has_node("Door"): n.get_node("Door").rotation.y=door*2
	for i in [-1,1]: n.get_node("Blink"+str(i)).visible=steer*i>.6 and sin(g.clock*11)>0
	avatar.position.y=.143
	avatar.rotation=Vector3(-.16,0,0)
	g.city.animate(avatar,0,0)
	for i in [2,4]: avatar.get_child(i).rotation.x=1.13
	lamp.position=position-transform.basis.z*1.8+Vector3.UP
	lamp.rotation=Vector3(-.19,rotation.y,0)

func crash():
	car.hp=maxf(0,car.hp-abs(speed)*.77)
	speed*=-.17
	velocity=Vector3.ZERO
	g.audio.beep(83,.23)

func view(dt):
	var aim=Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not car
	var target=position+Vector3.UP*(1.45 if not car else (3.75 if car.id==10 else 1.86))
	if aim: target+=Vector3.RIGHT.rotated(Vector3.UP,yaw)*.55
	var offset=Vector3.BACK.rotated(Vector3.RIGHT,-pitch).rotated(Vector3.UP,yaw)*(8.5 if car else (2.1 if aim else 4.5))
	var query=PhysicsRayQueryParameters3D.create(target,target+offset,1)
	var wall=get_world_3d().direct_space_state.intersect_ray(query)
	camera.position=wall.position-offset.normalized()*.2 if wall else target+offset
	camera.look_at(target)
	camera.fov=lerpf(camera.fov,51 if aim else 68+abs(speed)*.34,minf(1,dt*7))
