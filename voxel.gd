extends Node3D
# Instance one unit mesh per palette batch. Transform and colour travel per instance.
var batch=[]
var cube=BoxMesh.new()
var parts={}
func _init():
	cube.size=Vector3.ONE
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.roughness=0.78
	cube.material=mat

func b(x,y,z,w,h,d,c,angle=0.0):
	batch.append([Transform3D(Basis(Vector3.UP,angle).scaled_local(Vector3(w,h,d)),Vector3(x,y,z)),Color(c)])

func flush(parent,dist=0):
	if batch.is_empty(): return
	var m=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.use_colors=true
	m.mesh=cube
	m.instance_count=batch.size()
	for i in batch.size():
		m.set_instance_transform(i,batch[i][0])
		m.set_instance_color(i,batch[i][1])
	var node=MultiMeshInstance3D.new()
	node.multimesh=m
	node.visibility_range_end=dist
	parent.add_child(node)
	batch.clear()

func part(parent,id,pos,size,c):
	var obj=MeshInstance3D.new()
	obj.mesh=cube
	obj.position=pos
	obj.scale=size
	if not c in parts:
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(c)
		if c in ["ffde91","ff353d","68ddff","3afb93"]:
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		parts[c]=mat
	obj.material_override=parts[c]
	obj.name=id
	parent.add_child(obj)
	return obj

func sign3(parent,title,pos,angle=0.0,s=0.012):
	var l=Label3D.new()
	l.text=title
	l.position=pos
	l.rotation.y=angle
	l.font_size=48
	l.pixel_size=s
	l.outline_size=6
	l.visibility_range_end=75
	l.shaded=false
	parent.add_child(l)
	return l

const PALETTE=preload("res://art/detail/palette.gdshader")
var meshes={}
var dyes={}
func finish(colour,skin="ffffff",hair="ffffff",trim="ffffff",tint=false,gloss=false):
	var key=[colour,skin,hair,trim,tint,gloss]
	if not dyes.has(key):
		var mat=ShaderMaterial.new()
		mat.shader=PALETTE
		mat.set_shader_parameter("dye",Color(colour))
		mat.set_shader_parameter("complexion",Color(skin))
		mat.set_shader_parameter("hair",Color(hair))
		mat.set_shader_parameter("accent",Color(trim))
		mat.set_shader_parameter("window_light",.36 if tint else 1.0)
		mat.set_shader_parameter("finish",.29 if gloss else .81)
		dyes[key]=mat
	return dyes[key]

func piece(id,parent,mat,pos=Vector3.ZERO,dist=0):
	if not meshes.has(id):
		var source=load("res://art/detail/"+id+".glb").instantiate()
		meshes[id]=source.find_child("*",true,false).mesh
		source.free()
	var item=MeshInstance3D.new()
	item.mesh=meshes[id]
	item.name=id
	item.material_override=mat
	item.position=pos
	item.visibility_range_end=dist
	parent.add_child(item)
	return item

func person(coat,look=[]):
	var n=Node3D.new()
	var player=not look.is_empty()
	if not player:
		look=[randi()%3,randi()%3,randi()%3,randi()%8==0,randi()%9==0,randi()%3]
	var skin=["c78c66","7c4931","e6b692"][int(look[0])%3]
	var hair=["27212b","754635","d8a866"][int(look[1])%3]
	var shoe=["f7dfb6","df5633","191c29"][int(look[2])%3]
	var mat=finish(coat,skin,hair,shoe)
	var limit=0 if player else 39
	var torso=["anorak","bomber","denim"][int(look[5])%3 if look.size()>5 else 0]
	piece(torso,n,mat,Vector3.ZERO,limit)
	for i in [-1,1]:
		piece("trousers",n,mat,Vector3(.111*i,.807,0),limit)
		piece("sleeve",n,mat,Vector3(i*.307,1.317,0),limit)
	piece("face",n,mat,Vector3.ZERO,limit)
	piece(["crop","curls","braids"][int(look[1])%3],n,mat,Vector3.ZERO,limit)
	if look[3]:
		for i in [-1,1]:
			b(i*.084,1.564,-.196,.133,.069,.027,"131e2f")
			b(i*.084,1.58,-.214,.101,.01,.016,"617e95")
			b(i*.156,1.58,-.106,.019,.018,.18,"1a2134")
		b(0,1.572,-.19,.049,.013,.019,"eba85d")
	if look[4]:
		for i in range(-4,5): b(i*.029,1.197+abs(i)*.034,-.208,.033,.039,.023,"ffcf5a")
		b(0,1.162,-.216,.048,.06,.024,"fbc750")
	flush(n,limit)
	if not player:
		b(0,1.13,0,.56,.62,.3,coat)
		b(0,1.564,0,.32,.35,.32,skin)
		b(0,1.726,0,.34,.127,.34,hair)
		for i in [-1,1]: b(i*.118,.41,0,.197,.82,.232,"283042")
		flush(n,100)
		n.get_child(-1).visibility_range_begin=limit
	shadow(n,.64,.5)
	return n

func animate(n,t,amount,hit=0.0):
	for i in 4:
		n.get_child(i+1).rotation.x=hit if i==3 and hit>0 else sin(t)*amount*[1,-1,-1,1][i]
	n.get_child(0).position.y=abs(sin(t))*.023*amount
	for i in [5,6]:
		n.get_child(i).position.y=n.get_child(0).position.y
		n.get_child(i).rotation.y=sin(t)*amount*.086

# Model, half-width, half-length, belt height, driver-side hinge, roof.
const BODIES={
	"Hatch":["mini",.89,1.8,.98,-.94,1.51],
	"Saloon":["executive",.94,2.24,.98,-1.06,1.48],
	"SUV":["utility",1.01,2.33,.98,-1.04,1.81],
	"Sport":["roadster",.96,2.14,.844,-.88,1.26],
	"Super":["hyper",1.01,2.24,.844,-1.25,1.17],
	"Classic":["vintage",.92,2.18,.98,-.58,1.46],
	"Taxi":["hackney",.96,2.23,.98,-.92,1.85],
	"Van":["courier",1.02,2.72,1.04,-1.84,2.37],
	"Lorry":["haul",1.12,3.28,1.04,-3,2.78],
	"Bus":["meridian",1.12,3.72,1.04,-3.52,3.95],
	"Bike":["moto",.24,1.05,.84,0,1.14]}
func vehicle(info,mods={}):
	var n=Node3D.new()
	var kind=info[1]
	var body=BODIES.get(kind,BODIES.Van if kind=="Ambulance" else BODIES.Saloon)
	var c=mods.get("Paint",info[6])
	var w=body[1]
	var d=body[2]
	var belt=body[3]
	var h=body[5]
	var bike=kind=="Bike"
	var rim="e5b54a" if mods.has("Wheels") else "aebac4"
	var mat=finish(c,"ffffff","ffffff",rim,mods.has("Tint"),true)
	piece(body[0],n,mat,Vector3.ZERO,68)
	# All cars have a cheap outer shell beyond readable detail range.
	b(0,.62,0,w*2,.82,d*2,c)
	b(0,(h+.95)/2,.12,w*1.82,h-.95,d*1.39,"24374a")
	b(0,h,.12,w*1.9,.13,d*1.4,c)
	for i in [-1,1]: b(0,.344,i*d*.64,2*w+.06,.62,.63,"151827")
	flush(n,178)
	n.get_child(-1).visibility_range_begin=68
	var axles=Node3D.new()
	axles.name="Axles"
	n.add_child(axles)
	for i in [-1,1]:
		for s in ([1] if bike else [-1,1]):
			var pivot=Node3D.new()
			axles.add_child(pivot)
			pivot.position=Vector3(0 if bike else s*(w-.063),.365,i*(.697 if bike else d*.64))
			var wheel=piece("rim",pivot,mat,Vector3.ZERO,68)
			wheel.scale.x=s*(.69 if bike else 1.0)
			if bike:
				var second=piece("rim",pivot,mat,Vector3.ZERO,68)
				second.scale.x=-.69
		part(n,"Blink"+str(i),Vector3(i*w*.89,belt-.27,d+.073),Vector3(.095,.077,.043),"ffde91").hide()
	if not bike:
		var hinge=Node3D.new()
		hinge.name="Door"
		hinge.position=Vector3(w,.002,body[4])
		n.add_child(hinge)
		b(.006,.628,.531,.028,.347,1.041,c)
		b(.031,belt-.21,.856,.045,.052,.196,"222835")
		b(.019,.486,.531,.038,.042,1.044,Color(c).darkened(.19))
		flush(hinge,55)
		if kind in ["Police","Ambulance"]:
			for i in [-1,1]:
				for j in range(7): b(i*(w+.063),.714,-1.24+j*.41,.033,.268,.41,["daed4a","256fcd"][j%2])
		if kind=="Taxi": sign3(n,"TAXI",Vector3(0,2.035,.302),PI,.0027)
		if kind=="Bus":
			sign3(n,"12   BANK",Vector3(0,3.71,-d-.124),PI,.0057)
			sign3(n,"12",Vector3(0,2.41,d+.094),0,.007)
	if mods.has("Kit"): b(0,belt+.27,d-.2,2*w+.19,.116,.29,c)
	if mods.has("Exhaust"): b(-w*.61,.252,d+.08,.26,.135,.21,"d2d9da")
	if mods.has("Trim"): b(0,belt-.09,d+.042,w*1.24,.042,.04,"e9bc61")
	var plate_y=.637 if not bike else .688
	var plate_z=d+.084 if not bike else .81
	b(0,plate_y,plate_z,.53,.141,.049,"ffd039")
	sign3(n,mods.get("Plate","LS26 BSM"),Vector3(0,plate_y,plate_z+.032),0,.00215)
	flush(n,68)
	shadow(n,w*2.12,d*1.96)
	part(n,"Stop",Vector3(0,belt-.052,d+.082),Vector3(w*.85,.061,.05),"ff353d").hide()
	part(n,"Dent",Vector3(.15,belt,-d*.87),Vector3(w,.17,.42),"3e383d").hide()
	if kind=="Police": part(n,"Blue",Vector3(0,h+.171,0),Vector3(1,.17,.3),"68ddff")
	return n

func roll(n,travel,steering=0.0):
	for pivot in n.get_node("Axles").get_children():
		if pivot.position.z<0: pivot.rotation.y=-steering*.48
		for wheel in pivot.get_children(): wheel.rotation.x-=travel/.36

var models={
	"cab":preload("res://art/models/cab.glb"),
	"coupe":preload("res://art/models/coupe.glb"),
	"hatch":preload("res://art/models/hatch.glb"),
	"saloon":preload("res://art/models/saloon.glb"),
	"postbox":preload("res://art/models/postbox.glb"),
	"puffer":preload("res://art/models/puffer.glb"),

	"clock":preload("res://art/models/clock.glb"),
	"kiosk":preload("res://art/models/kiosk.glb"),
	"grille":preload("res://art/models/grille.glb"),
	"deck":preload("res://art/models/deck.glb"),
	"satchel":preload("res://art/models/satchel.glb")}
func model(id,parent,pos,tint=""):
	var n=models[id].instantiate()
	parent.add_child(n)
	n.position=pos
	for m in n.find_children("*","MeshInstance3D",true,false):
		m.material_override=cube.material
		if tint!="":
			if not parts.has("paint"+tint):
				var paint=cube.material.duplicate()
				paint.albedo_color=Color(tint)
				parts["paint"+tint]=paint
			m.material_override=parts["paint"+tint]
		m.visibility_range_end=310 if id=="clock" else 85
	return n

func shadow(parent,w,d):
	var m=part(parent,"Shadow",Vector3(0,.075,0),Vector3(w,.01,d),"17172178")
	m.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
