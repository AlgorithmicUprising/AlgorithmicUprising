extends SceneTree
# Physical clearance envelope, independent of the skate controller.
const City=preload("res://city.tscn")
var space:PhysicsDirectSpaceState3D
var envelope:=PhysicsShapeQueryParameters3D.new()
var failures:=0
var poses:=0
var surfaces:=0

func _initialize():call_deferred("run")

func fail(message:String):
	failures+=1
	if failures<=10:push_error(message)

func support(p:Vector2,expected:float,tolerance:=.025):
	var pos:=Vector3(p.x,0,p.y)
	var ray:=PhysicsRayQueryParameters3D.create(pos+Vector3.UP*1.0,pos-Vector3.UP,1)
	var hit:=space.intersect_ray(ray)
	surfaces+=1
	if hit.is_empty() or absf(hit.position.y-expected)>tolerance or hit.normal.y<.98:
		fail("Surface mismatch at "+str(p)+" expected "+str(expected)+" got "+str(hit.get("position")))

func pose(p:Vector2,dir:Vector2):
	var right:=Vector2(-dir.y,dir.x)
	for side in [-.95,.95]:
		support(p+right*side,0)
	envelope.transform=Transform3D(Basis(Vector3.UP,atan2(dir.x,dir.y)),Vector3(p.x,1.0,p.y))
	poses+=1
	if not space.intersect_shape(envelope,1).is_empty():fail("Obstructed lane "+str(p))

func straight(a:Vector2,b:Vector2):
	var dir:=(b-a).normalized()
	var side:=Vector2(-dir.y,dir.x)
	var count:=ceili(a.distance_to(b)/.5)
	for i in count+1:
		var p:=a.lerp(b,float(i)/count)
		pose(p+side*2,dir)
		pose(p-side*2,-dir)

func run():
	var city=City.instantiate()
	root.add_child(city)
	for i in 3:await physics_frame
	space=city.get_world_3d().direct_space_state
	var box:=BoxShape3D.new()
	box.size=Vector3(2,1.8,4.5)
	envelope.shape=box
	envelope.collision_mask=1
	var center:=Vector2(52,104)
	straight(Vector2(52,61),Vector2(52,126))
	straight(Vector2(9,104),Vector2(210,104))
	straight(Vector2(210,104),Vector2(245,81))
	var bend:=Vector2(210,104)
	var east:=Vector2.RIGHT
	var northeast:=(Vector2(245,81)-bend).normalized()
	for direction in [1,-1]:
		var incoming:Vector2=east if direction==1 else -northeast
		var outgoing:Vector2=northeast if direction==1 else -east
		var angle:=incoming.angle_to(outgoing)
		var side_a:=Vector2(-incoming.y,incoming.x)
		var side_b:=Vector2(-outgoing.y,outgoing.x)
		var bisector:=(side_a+side_b).normalized()
		var corner:=bend+bisector*2/bisector.dot(side_a)
		var start:=corner-incoming*8*tan(absf(angle)/2)
		var radial:Vector2=-side_a*signf(angle)*8
		for i in 25:
			pose(start-radial+radial.rotated(angle*i/24),incoming.rotated(angle*i/24))
	for x in range(200,209):
		for side in [-1,1]:
			support(Vector2(x,104+side*5.2),.12*clampf((absf(x-204)-2)/2,0,1),.035)
	for x in [78,154,197,204]:
		var end_z:=112.0 if x==197 else 115.0
		for i in 15:
			var t:=i/14.0
			support(Vector2(x,lerpf(110.4,end_z,t)),0.0 if x==204 else .12*(1-t),.20 if x==197 else .035)
	# Sweep all eight 90-degree turns, with endpoints on the correct lane centers.
	for incoming in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]:
		for hand in [-1,1]:
			var right:=Vector2(-incoming.y,incoming.x)
			var exit_dir:Vector2=right*hand
			var end_right:=Vector2(-exit_dir.y,exit_dir.x)
			var corner:Vector2=center+right*2+end_right*2
			var radius:=5.0
			var axis:Vector2=corner-incoming*radius+exit_dir*radius
			for i in 33:
				var angle:=float(hand)*PI*.5*i/32
				pose(axis+(-exit_dir*radius).rotated(angle),incoming.rotated(angle))
	# Both sidewalks and the flush, marked crossing across each approach.
	for dir in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]:
		var side:=Vector2(-dir.y,dir.x)
		for d in range(5,20):
			for s in [-1,1]:
				var height:=.12*clampf((d-9.0)/2,0,1)
				support(center+dir*d+side*s*5.2,height,.035)
		for j in range(-10,11):support(center+dir*7+side*j*.52,0)
	for x in range(72,196):
		for z in [98.8,109.2]:support(Vector2(x,z),.12,.035)
	print("RUST_CLEARANCE poses=",poses," surface_probes=",surfaces," failures=",failures)
	quit(int(failures!=0))
