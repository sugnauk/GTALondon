extends SubViewport
# A separate world lets inspection pause the street, with consistent light at night.
var camera=Camera3D.new()
var pivot=Node3D.new()
var specimen
var zoom=1.0
var distance=5.0
var yaw=.88
var title=""
var caption=""
var wardrobe=false
var held=false

func _ready():
	size=Vector2i(758,540)
	own_world_3d=true
	render_target_update_mode=SubViewport.UPDATE_ONCE
	msaa_3d=Viewport.MSAA_2X
	var world=WorldEnvironment.new()
	world.environment=Environment.new()
	world.environment.background_mode=Environment.BG_COLOR
	world.environment.background_color=Color("202e3f")
	world.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color=Color("dae5ff")
	world.environment.ambient_light_energy=.66
	add_child(world)
	add_child(camera)
	add_child(pivot)
	camera.fov=36
	camera.current=true
	for i in [-1,1]:
		var light=DirectionalLight3D.new()
		light.rotation=Vector3(-.78,i*.96+(PI if i<0 else 0.0),0)
		light.light_color=Color("ffe8cc") if i>0 else Color("b9dbff")
		light.light_energy=1.02 if i>0 else .66
		add_child(light)
	var plinth=MeshInstance3D.new()
	plinth.mesh=CylinderMesh.new()
	plinth.mesh.top_radius=1.0
	plinth.mesh.bottom_radius=1.0
	plinth.mesh.height=.14
	plinth.mesh.radial_segments=48
	plinth.position.y=-.082
	plinth.name="Plinth"
	var material=StandardMaterial3D.new()
	material.albedo_color=Color("3d5164")
	plinth.material_override=material
	add_child(plinth)

func inspect(g,page,index,option):
	if specimen: specimen.queue_free()
	wardrobe=page=="Wardrobe"
	var radius=1.0
	if wardrobe:
		var appearance=next_look(g,index)
		specimen=g.city.person(appearance[0],appearance[1])
		g.city.model("satchel",specimen,Vector3.ZERO)
		title=option.split("   ")[0]
		caption="Preview   /   Enter to wear for £20"
		pivot.position.y=.92
		distance=3.53
		yaw=.41
	else:
		var id=index if page=="Dealers" else g.p.car.id
		var info=g.db.cars[id]
		var mods={} if page=="Dealers" else g.p.car.mods
		specimen=g.city.vehicle(info,mods)
		title=info[0]
		caption="%s   /   %d mph   /   £%d"%[info[1],roundi(info[3]*2.237),info[2]]
		var body=g.city.BODIES.get(info[1],g.city.BODIES.Van if info[1]=="Ambulance" else g.city.BODIES.Saloon)
		pivot.position.y=body[5]*.49
		radius=body[2]*1.22
		distance=maxf(3.94,radius*2.64)
		yaw=.79
	add_child(specimen)
	get_node("Plinth").scale=Vector3(radius,1,radius)
	zoom=1.0
	show_model()

func next_look(g,index):
	var look=g.s.look.duplicate()
	if look.size()<6: look.append(0)
	var coat=g.s.coat
	if index==6:
		var colours=g.economy.colours
		coat=colours[(colours.find(coat)+1)%colours.size()]
	else:
		look[index]=(int(look[index])+1)%(2 if index in [3,4] else 3)
	return [coat,look]

func _process(dt):
	if not specimen: return
	var spin=int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A))
	var change=int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))
	if spin or change:
		yaw+=dt*spin*2.15
		zoom=clampf(zoom+change*dt,.65,1.28)
		show_model()

func show_model():
	specimen.rotation.y=yaw
	var pitch=.106 if wardrobe else .29
	camera.position=pivot.position+Vector3.FORWARD.rotated(Vector3.RIGHT,pitch)*distance*zoom
	camera.look_at(pivot.position)
	render_target_update_mode=SubViewport.UPDATE_ONCE
