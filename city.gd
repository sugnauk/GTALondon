extends "res://voxel.gd"
const X=[-480,-330,-175,0,140,300,480]
const Z=[-480,-310,-160,-36,36,150,270,380,480]
const BRIDGES=[-330,0,300]
var db
var chunks={}
var lights=[]
var rng=RandomNumberGenerator.new()
var indoor=Vector3(0,0,650)
var jail=Vector3(0,0,720)
var ground=StaticBody3D.new()
func solid(p,size):
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=size
	col.position=p
	ground.add_child(col)

func district(p):
	if p.y>0: return "Docklands" if p.x>300 else "South London"
	if p.y< -310: return "North London"
	if p.x< -175: return "West London"
	if p.x>300: return "Canary Wharf"
	return "East London" if p.x>140 else "Central London"

func road(a,bz,length,angle):
	var p=Vector3(a,.012,bz)
	var forward=Vector3.FORWARD.rotated(Vector3.UP,angle)
	var side=Vector3.RIGHT.rotated(Vector3.UP,angle)
	b(a,.009,bz,12,.018,length,"393e49",angle)
	for i in [-1,1]:
		for step in [5.1,5.34]:
			var q=p+side*i*step
			b(q.x,.035,q.z,.088,.015,length,"dbab45",angle)
	for j in range(0,int(length)-6,6):
		var q=p+forward*(j-length/2+3)
		b(q.x,.04,q.z,.15,.014,2.8,"e0e0cf",angle)

func build(data):
	db=data
	add_child(ground)
	solid(Vector3(0,-.5,0),Vector3(1100,1,1600))
	for i in [-1,1]:
		b(0,-.12,i*275,1100,.16,500,"373e49")
		for x in X: road(x,i*258,444,0)
	b(0,-.1,0,1100,.13,50,"27617a")
	for i in 480: b(randf_range(-490,490),-.023,randf_range(-25,25),randf_range(.5,7),.016,.2,"488392")
	for xi in X.size()-1:
		for zi in Z.size()-1:
			if zi==3: continue
			var w=X[xi+1]-X[xi]-12
			var d=Z[zi+1]-Z[zi]-12
			var x=X[xi]+6+w*.5
			var z=Z[zi]+6+d*.5
			b(x,-.049,z,w,.1,d,"898989")
			for i in [-1,1]:
				b(x,.021,z+i*(d*.5-.12),w,.05,.24,"b8b2a5")
				b(x+i*(w*.5-.12),.021,z,.24,.05,d,"b8b2a5")
			if (xi==1 and zi==0) or (xi==5 and zi==7): b(x,.005,z,w-7,.01,d-7,"49684a")
	for x in BRIDGES:
		road(x,0,72,0)
		for i in [-1,1]:
			b(x+i*5.8,.61,0,.23,1.2,53,"2e6466")
			solid(Vector3(x+i*5.8,.61,0),Vector3(.23,1.2,53))
			for z in range(-24,25,8): b(x+i*5.8,1.35,z,.45,.44,.45,"fce48e")
	for z in Z: road(0,z,976,PI/2)
	road(-252.5,-395,230,-.74)
	road(390,430,206,-1.064)
	for x in range(-145,-18,13):
		for j in range(3): b(x+j*3,.038,195,.1,.024,5,"eee8d4")
	for i in 18:
		var a=i*TAU/18
		b(-330+sin(a)*8,.046,380+cos(a)*8,3,.02,6,"393e49",a)
	b(-330,.13,380,7,.24,7,"698055")
	solid(Vector3(-330,.2,380),Vector3(7,.4,7))
	for x in X:
		for z in Z:
			for i in [-1,1]:
				b(x+i*6.6,1.7,z+6.6,.16,3.4,.16,"232935")
				b(x+i*6.6,3,z+6.6,.47,1,.49,"1a1e28")
				lights.append(part(self,"Signal",Vector3(x+i*6.6,3,z+6.6),Vector3(.51,.31,.51),"3afb93"))
			for j in 8: b(x-4.4+j*1.26,.056,z+9,.58,.022,2.6,"eae8d5")
	flush(self)
	for id in db.sites:
		var p=db.sites[id]
		var side=1 if int(p.y)-9 in Z else -1
		var c=["ac3842","186256","314874","843950","ac632a"][abs(hash(id))%5]
		b(p.x,2,p.y+side*3,13,4,3,c)
		b(p.x,1.56,p.y+side*1.46,12,2.8,.15,"253c50")
		for j in range(-5,6):
			b(p.x+j,1.5,p.y+side*1.34,.09,3,.15,c)
			b(p.x+j,2.81,p.y+side*1.33,.85,.1,.16,"ffd997")
		b(p.x,3.5,p.y+side,12.8,1,.9,c)
		b(p.x,4,p.y+side,13,.11,1.08,"ffe3ac")
		solid(Vector3(p.x,2,p.y+side*3),Vector3(13,4,3))
		sign3(self,id.to_upper()+"   •   "+("SE1" if p.y>0 else "EC2"),Vector3(p.x,3.48,p.y+side*.51),PI if side>0 else 0,.019)
		flush(self,155)
	landmarks()
	rooms()
	stream(Vector2(-40,279))

func stream(p):
	for xi in X.size()-1:
		for zi in Z.size()-1:
			if zi==3: continue
			var a=Vector2(X[xi],Z[zi])
			var size=Vector2(X[xi+1],Z[zi+1])-a
			var mid=a+size/2
			var dist=mid.distance_to(p)
			if dist<202 and not chunks.has(mid):
				var node=Node3D.new()
				add_child(node)
				chunks[mid]=node
				block(node,a,size,mid)
			elif dist>275 and chunks.has(mid):
				chunks[mid].queue_free()
				chunks.erase(mid)

func block(node,a,size,mid):
	rng.seed=hash(mid)
	var old=ground
	ground=StaticBody3D.new()
	node.add_child(ground)
	var detail=[]
	var zone=district(mid)
	var park=mid==Vector2(-252.5,-395) or mid==Vector2(390,430)
	for s in [-1,1]:
		var z=mid.y+s*(size.y/2-7)
		for x in range(int(a.x)+13,int(a.x+size.x)-10,26):
			b(x,2.95,z,.13,5.9,.13,"303844")
			b(x,5.9,z+s,.16,.16,2,"303844")
			b(x,5.82,z+s*1.87,.54,.15,.95,"ffe2a0")
			b(x+1,.48,z,.58,.96,.58,"22483d")
			if rng.randf()<.46:
				tree(x+5,z)
		if park: continue
		var cols=int((size.x-24)/16)
		var w=(size.x-24)/cols
		for j in cols:
			if j==cols/2: continue
			var x=a.x+12+w*(j+.5)
			var depth=min(29,size.y*.5-19)
			var front=mid.y+s*(size.y*.5-12)
			var floors=rng.randi_range(2,4)
			if zone=="Canary Wharf": floors=rng.randi_range(9,23)
			if zone=="Central London": floors+=3
			if zone=="Docklands": floors=2
			var c=["904c3e","ad7054","804d45","b49870","996252","81554c"][rng.randi()%6]
			if zone=="West London": c="dac9ad"
			if floors>8: c="485e71"
			var h=floors*3.3
			var cz=front-s*depth*0.5
			b(x,h/2,cz,w-.12,h,depth,c)
			solid(Vector3(x,h/2,cz),Vector3(w-.12,h,depth))
			b(x,h,cz,w+.05,.45,depth+.3,"393949")
			if floors<5:
				for k in 4: b(x,h+k*.49,cz,w-.1,.55,depth-k*3,"474553")
				for k in 3: b(x+w*.33+k*.49,h+2.4,cz,.43,2,.6,"9f5b44")
			var coarse=batch
			batch=detail
			for f in floors:
				var y=f*3.3+1.7
				b(x,y+1.32,front,w,.23,.41,"d4be9c")
				for k in 5:
					var xx=x+(k-2)*w/5
					var colour="ffcd88" if rng.randf()<.23 else "304155"
					b(xx,y,front,2.04,2,.26,"dfcfb4")
					b(xx,y,front,1.8,1.75,.3,colour)
					b(xx,y,front,.09,1.8,.34,"c7bfae")
					b(xx,y+.3,front,1.81,.08,.34,"c7bfae")
					b(xx,y-1,front,2.26,.14,.48,"ede0c7")
				for i in [-1,1]:
					if j in [0,cols-1,cols/2-1,cols/2+1]:
						for k in 4: b(x+i*w/2,y,cz+(k-1.5)*depth/4,.15,1.85,2,"36445a")
			b(x,1.29,front,1.65,2.58,.55,"1e393a")
			b(x+.46,1.23,front,.12,.14,.67,"ffa637")
			batch=coarse
	for i in (26 if park else 8):
		var p=mid+Vector2(rng.randf_range(-1,1),rng.randf_range(-1,1))*(size*.5-Vector2(18,18))
		if not park or abs(p.x-p.y+mid.y-mid.x)>18: tree(p.x,p.y)
	flush(node,235)
	batch=detail
	flush(node,152 if OS.has_feature("web") else 215)
	ground=old

func tree(x,z):
	b(x,2.3,z,.52,4.6,.52,"5b453c")
	for i in 5: b(x+rng.randf_range(-1.4,1.4),rng.randf_range(4,6.6),z+rng.randf_range(-1,1),3.1,3.1,3.1,["486742","648451","385744"][i%3])

func landmarks():
	model("clock",self,Vector3(-24,0,-49))
	for z in Z:
		for x in [-314,-157,-28,123,284,451]:
			model("kiosk",self,Vector3(x,0,z+7))
			model("postbox",self,Vector3(x-14,0,z-7))
			solid(Vector3(x,1.25,z+7),Vector3(1,2.5,1))
	for i in 60:
		var a=TAU*i/60
		b(60+27*cos(a),30+27*sin(a),26,3,3,1.6,"e0dfdb")
		if i%5==0:
			b(60+28*cos(a),30+28*sin(a),26,4,3,3,"688aa3")
			for k in 26: b(60+k*cos(a),30+k*sin(a),26,1,1,.5,"b8c6c8")
	for i in range(-15,16):
		b(60+i,30-abs(i)*2,26,2,3,2,"dddedd")
	for i in range(160,290,16):
		b(i,3,211,4,6,24,"844c3b")
		b(i,7,211,16,2,24,"703934")
		for s in [-1,1]: b(i+s*2,5,211,3,2,24,"ae7352")
		solid(Vector3(i,3,211),Vector3(4,6,24))
	flush(self)

func rooms():
	for z in [650,720]:
		var r=7 if z==650 else 19
		b(0,-.04,z,2*r,.08,2*r,"a57854" if r==7 else "73777c")
		for i in [-1,1]:
			for j in [0,1]:
				var pos=Vector3(i*r*j,2.6,z+i*r*(1-j))
				var size=Vector3(.3 if j else 2*r,5.2,2*r if j else .3)
				b(pos.x,pos.y,pos.z,size.x,size.y,size.z,"d5ba92" if r==7 else "888e96")
				solid(pos,size)
		b(0,1.6,z-r+.18,2.3,3.2,.2,"26444b")
		sign3(self,"EXIT",Vector3(0,3.6,z-r+.3))
	for i in range(-6,7): b(i,.014,650,.03,.02,14,"745947")
	b(0,.035,650,6,.04,5,"984537")
	for i in [-1,1]:
		b(i*2.7,.065,650,.16,.02,4.6,"f1bf72")
		b(i*4.3,2.45,643.2,4,3,.2,"577f91")
		for k in range(-1,2): b(i*4.3+k,2.45,643.35,.11,3,.18,"ede3c8")
		b(i*4.3,2.45,643.37,4,.12,.2,"ede3c8")
	b(-5,.53,649,2,1,5,"326564")
	b(-6,1,649,.52,1.55,5,"27494e")
	for i in range(-1,2): b(-5,.98,649+1.61*i,1.5,.35,1.52,"468380")
	b(5,.52,649,2,1,5,"6f4531")
	b(5,1.1,649,2.2,.2,5.2,"e9cfa2")
	b(5.8,2.25,649,.22,2,3,"202333")
	for i in range(-5,6,2):
		b(i,4.25,646,.8,.28,.8,"ffe2a0")
		b(i,4.65,646,.04,.65,.04,"383035")
	for i in range(-15,16,5):
		b(i,.48,734,3,.96,4,"3b5568")
		for k in range(9): b(i-2+k*.5,2,731,.08,4,.09,"2b3342")
		b(i,.6,711,3,1.2,1,"5a4d47")
	for p in [[-12,719,"LAUNDRY"],[12,719,"YARD"],[0,710,"CANTEEN"],[0,730,"CONTACT"]]:
		sign3(self,p[2],Vector3(p[0],2.8,p[1])).billboard=BaseMaterial3D.BILLBOARD_ENABLED
	flush(self,95)
