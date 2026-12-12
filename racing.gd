extends Node3D
# Race ghost follows the same checkpoint line, independent of civilian pathing.
var g
var ghost
var path=[]
var start_time=0.0
var limit=0
var progress=0.0
var distance=0.0
var speed=0.0
func configure(game,kind,points):
	g=game
	reset()
	for a in points: path.append(Vector2(a[0],a[1]))
	for i in range(1,path.size()): distance+=path[i-1].distance_to(path[i])
	speed=21 if kind=="Drag" else (23 if kind=="Sport championship" else 14)
	limit=maxf(15,distance/speed+6)
	if kind in ["Time trial","Drift"]: return
	ghost=g.city.vehicle(g.db.cars[6 if kind=="Bike cup" else 3],{"Paint":"b34677","Plate":"DEE"})
	add_child(ghost)
	ghost.position=g.v3(path.pop_front())
	g.city.sign3(ghost,"DEE",Vector3.UP*2.5,0,.009).billboard=BaseMaterial3D.BILLBOARD_ENABLED
func tick(dt):
	if not ghost or path.is_empty(): return
	start_time+=dt
	var dest=g.v3(path.front())
	var dir=ghost.position.direction_to(dest)
	ghost.rotation.y=lerp_angle(ghost.rotation.y,atan2(-dir.x,-dir.z),minf(1,dt*9))
	var prev=ghost.position
	ghost.position=ghost.position.move_toward(dest,minf(speed,8*start_time)*dt)
	progress+=prev.distance_to(ghost.position)
	g.city.roll(ghost,prev.distance_to(ghost.position))
	if ghost.position.distance_to(dest)<.3: path.pop_front()
func reset():
	if ghost: ghost.queue_free()
	ghost=null
	path=[]
	progress=0
	distance=0
	start_time=0
