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

func person(coat,look=[0,0,0,0,0]):
	var n=Node3D.new()
	var skin=["c78c66","7c4931","e6b692"][int(look[0])%3]
	var hair=["27212b","794732","d7ae6b"][int(look[1])%3]
	b(0,1.49,0,.35,.4,.34,skin)
	b(0,1.67,.01,.39,.13+look[1]*.03,.39,hair)
	b(0,1.54,.15,.38,.22,.1,hair)
	b(0,1.11,0,.46,.52,.29,coat)
	b(0,1.31,.13,.52,.2,.31,coat)

	b(0,.84,0,.45,.15,.3,"232536")
	b(0,1.08,-.16,.025,.45,.018,"ced5cb")
	for i in [-1,1]:
		b(i*.092,1.51,-.174,.045,.04,.025,"23202a")
		if look[3]: b(i*.1,1.52,-.2,.18,.085,.04,"27243c")
	if look[4]: b(0,1.28,-.18,.23,.045,.04,"f9c445")
	flush(n)
	for i in [-1,1]:
		var leg=Node3D.new()
		n.add_child(leg)
		leg.position=Vector3(.123*i,.79,0)
		b(0,-.36,0,.21,.68,.235,"29304a")
		b(0,-.7,-.03,.23,.16,.32,["f7dfb6","df5633","141724"][int(look[2])%3])
		flush(leg)
		var arm=Node3D.new()
		n.add_child(arm)
		arm.position=Vector3(i*.32,1.32,0)
		b(0,-.235,0,.17,.5,.23,coat)
		b(0,-.54,0,.15,.16,.19,skin)
		flush(arm)
	model("puffer",n,Vector3.ZERO,coat)
	shadow(n,.64,.5)
	return n

func animate(n,t,amount,hit=0.0):
	for i in 4:
		n.get_child(i+1).rotation.x=hit if i==3 and hit>0 else sin(t)*amount*[1,-1,-1,1][i]

func vehicle(info,mods={}):
	var n=Node3D.new()
	var kind=info[1]
	var c=mods.get("Paint",info[6])
	var tall=kind in ["Van","Lorry","Bus","Ambulance"]
	var bike=kind=="Bike"
	var glass="101623" if mods.has("Tint") else "344962"
	var h=3.75 if kind=="Bus" else (2.44 if tall else (1.7 if kind in ["Taxi","SUV"] else 1.4))
	var d=3.7 if kind=="Bus" else (2.8 if tall else (1.73 if kind=="Hatch" else 2.11))
	var w=1.04 if tall else .92
	if bike:
		w=.3
		d=1.05
		b(0,.63,0,.48,.53,1.42,c)
		b(0,.95,-.6,.8,.1,.13,"15182a")
		b(0,.89,.17,.49,.1,.75,"282131")
	else:
		b(0,.41,0,w*1.98,.37,d*1.97,"222534")
		if tall:
			b(0,.68,0,w*2,.54,d*2,c)
			b(0,.94,0,w*1.93,.13,d*1.93,c)
		else:
			var shell="saloon"
			if kind in ["Taxi","SUV"]: shell="cab"
			if kind in ["Sport","Super"]: shell="coupe"
			if kind=="Hatch": shell="hatch"
			var shell_node=model(shell,n,Vector3.ZERO,c)
			shell_node.scale=Vector3(w,1,d)
			h={"cab":1.79,"coupe":1.31,"saloon":1.48,"hatch":1.54}[shell]
		model("grille",n,Vector3(0,0,-d))
		var cabin=d*(.96 if tall else (.67 if kind in ["Hatch","Taxi","SUV"] else .535))
		var offset=0 if tall else (.32 if kind in ["Hatch","Taxi","SUV"] else .2)
		b(0,(h+.95)/2,offset,w*1.83,h-.95,cabin*2,glass)
		if tall: b(0,h,offset,w*1.88,.13,cabin*2,c)
		b(0,.67,-d,.84,.27,.04,"232637")
		if kind=="Bus":
			model("deck",n,Vector3(0,0,d))
			b(0,2.32,0,2,.49,2*d,c)
			b(0,3.51,-d,.95,.33,.08,"1d2132")
			sign3(n,"12   BANK",Vector3(0,3.51,-d-.05),PI,.004)
		elif tall: b(0,1.56,.64,2,1.72,d*1.48,c)
		for i in [-1,1]:
			for j in range(7 if tall else 0):
				b(i*w*.91,(h+.96)/2,offset-cabin+2*cabin*j/(6 if tall else 2),.11,h-.94,.105,c)
			b(i*(w+.08),1.03,-.7,.23,.12,.18,c)
			for j in [-1,1]:
				b(i*w*.95,.53,j*d*.63,.18,.53,.85,"191e2a")
			if kind in ["Police","Ambulance"]:
				for j in 6: b(i*(w+.01),.73,-1.25+j*.5,.04,.29,.5,["d3ec40","2674dc"][j%2])
		if kind=="Taxi": b(0,h+.17,0,.63,.25,.28,"ffc331")
		if mods.has("Kit"): b(0,1.15,d-.2,2.06,.15,.4,c)
		if mods.has("Exhaust"): b(-.65,.31,d,.35,.2,.3,"cdd2de")
		if mods.has("Trim"): b(0,1.07,offset+cabin,.98,.1,.06,"e9bc61")
		b(0,.57,d,.57,.15,.05,"ffbf29")
		sign3(n,mods.get("Plate","LS26 BSM"),Vector3(0,.57,d+.032),0,.0022)
		part(n,"Door",Vector3(w,.75,-.3),Vector3(.06,.5,1.1),c)
	for i in [-1,1]:
		for j in ([0] if bike else [-1,1]):
			var x=j*w*.91
			var z=i*d*.64
			for a in 3:
				b(x,.355,z,.28,.72-a*.12,.36+a*.17,"151721")
			b(x,.355,z,.3,.38,.38,"ecb34e" if mods.has("Wheels") else "9faabb")
			b(x,.355,z,.32,.17,.17,"454452")
		b(i*w*.73,.77,-d,.36,.17,.06,"fff4cb")
		b(i*w*.75,.79,d,.33,.18,.05,"ab2631")
		part(n,"Blink"+str(i),Vector3(i*w*.92,.82,d+.03),Vector3(.14,.12,.04),"ffde91").hide()
	flush(n)
	shadow(n,w*2.12,d*1.96)
	part(n,"Stop",Vector3(0,.93,d+.02),Vector3(w,.065,.05),"ff353d").hide()
	part(n,"Dent",Vector3(.15,.97,-d*.87),Vector3(w,.17,.42),"3e383d").hide()
	if kind=="Police":
		part(n,"Blue",Vector3(0,h+.12,0),Vector3(1,.17,.3),"68ddff")
	return n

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
