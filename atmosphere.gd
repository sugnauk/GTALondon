extends Node3D
var sun=DirectionalLight3D.new()
var env=Environment.new()
var wet=false
var weather=0
var hour=16.5
var timer=80
var names=["Bright","Rain","Mist","Storm"]
var rain=CPUParticles3D.new()
var flash=0.0
func _ready():
	var w=WorldEnvironment.new()
	w.environment=env
	add_child(w)
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	env.sky.sky_material=ProceduralSkyMaterial.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ccd7ff")
	env.fog_enabled=true
	add_child(sun)
	sun.shadow_enabled=not OS.has_feature("web")
	sun.directional_shadow_max_distance=62
	add_child(rain)
	rain.amount=850
	rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents=Vector3(13,2,13)
	rain.gravity=Vector3(3,-35,0)
	rain.mesh=BoxMesh.new()
	rain.mesh.size=Vector3(.018,.48,.018)
	rain.emitting=false
func tick(g,dt):
	hour=fmod(hour+dt*.024,24)
	timer-=dt
	if timer<0:
		timer=randf_range(48,110)
		weather=(weather+randi_range(1,3))%4
	wet=weather in [1,3]
	rain.emitting=wet and g.room==""
	rain.position=g.p.position+Vector3.UP*10
	var day=clampf(sin((hour-6)*PI/12)*1.7,0,1)
	if g.room!="": day=.87
	if weather==3 and randf()<dt*.065:
		flash=1
		g.audio.beep(49,.68)
	flash=maxf(0,flash-dt*4)
	sun.rotation=Vector3(-.34-day*.68,hour*.21,0)
	sun.light_color=Color("ffc287").lerp(Color.WHITE,day*.65)
	sun.light_energy=day*(.61 if wet else 1.22)+flash
	env.ambient_light_energy=.38+day*.36
	env.background_energy_multiplier=.11+day*.8+flash
	env.fog_light_color=Color("1b2547").lerp(Color("b8c9d8") if weather else Color("efceb2"),day)
	env.fog_density=[.0048,.008,.019,.012][weather]
	g.city.cube.material.roughness=.23 if wet else .79
