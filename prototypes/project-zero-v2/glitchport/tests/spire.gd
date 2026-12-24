extends "res://tests/keyboard_ride.gd"

var crest := 0.0
var falling := false

func _initialize():
	call_deferred("run")

func observe(pos:Vector3,label:String):
	if label=="Cooling Ramp":
		crest=maxf(crest,pos.y)
	if label=="miss to sorter" and not rider.is_on_floor() and rider.velocity.y < -3:
		falling=true

func run():
	city=City.instantiate()
	root.add_child(city)
	rider=city.player
	for frame in 24: await physics_frame
	for district in 7:
		await ride(Plan.pts(Plan.LINKS[district]),Plan.LINK_NAMES[district])
	var lines:=Plan.routes(7)
	for line in lines:
		await ride(line.points,line.name,8.0,1.25)
	var climb:PackedVector3Array=lines[2].points
	await ride(climb.slice(0,5),"service climb",7.0,1.0)
	# Leave the elevated inside edge and land on the lower Sorter Loop.
	await ride(PackedVector3Array([Vector3(96,0,331),Vector3(121,0,331)]),"miss to sorter",7.0,1.0)
	if not falling or not rider.is_on_floor() or absf(rider.position.y)>.4: failures+=1
	await ride(lines[1].points.slice(7),"lower public return")
	await ride(PackedVector3Array([Vector3(191,0,355),Vector3(191,0,362)]),"tower approach",5.0,.5)
	press(KEY_A,false)
	press(KEY_D,false)
	press(KEY_S,false)
	press(KEY_W,true)
	press(KEY_SHIFT,true)
	press(KEY_SPACE,true)
	var contact := false
	var max_z := 0.0
	for frame in 120:
		if frame==40: press(KEY_SPACE,false)
		await physics_frame
		max_z=maxf(max_z,rider.position.z)
		contact=contact or rider.is_on_wall()
	press(KEY_SHIFT,false)
	press(KEY_W,false)
	press(KEY_S,true)
	for frame in 90: await physics_frame
	if not contact or max_z>=364.5 or absf(rider.position.x-191)>12: failures+=1
	print("TOWER_APPROACH wall_contact=",contact," furthest_z=",max_z," facade_z=364.5")
	await ride(PackedVector3Array([Vector3(191,0,355)]),"frontage to river road",5.0,.75)
	await ride(Plan.pts(Plan.LINKS[7]),"river exit to Yard")
	if crest<15 or city.local_routes.size()!=24 or city.practice.step!=city.practice.Step.FREE_SKATE: failures+=1
	print("SPIRE_QA crest=",crest," missed_and_fell=",falling," failures=",failures)
	quit(int(failures!=0))
