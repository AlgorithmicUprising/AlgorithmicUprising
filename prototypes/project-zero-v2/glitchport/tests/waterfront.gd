extends "res://tests/keyboard_ride.gd"
var closest_seat := INF
var closest_edge := INF

func _initialize(): call_deferred("run")

func observe(pos:Vector3,label:String):
	if label=="seat clearance":
		var seat:=Vector3(-261,.48,147.9)
		if absf(pos.x-seat.x)<1.7: closest_seat=minf(closest_seat,seat.z-.36-pos.z)
	if label=="seawall clearance" and absf(pos.x-50)<5:
		closest_edge=minf(closest_edge,408.85-pos.z)

func run():
	city=City.instantiate()
	root.add_child(city)
	rider=city.player
	var shortcut:=Plan.pts(Plan.BYPASSES[1])
	var outward:=shortcut.duplicate()
	outward.reverse()
	var route:=outward.duplicate()
	route.append_array(Plan.pts(Plan.LINKS[5]).slice(1))
	route.append_array(Plan.pts(Plan.LINKS[6]).slice(1))
	route.append_array(Plan.pts(Plan.LINKS[7]).slice(1))
	rider.reset(route[0])
	for frame in 24: await physics_frame
	await ride(route,"Rust - Flats - Cold Row - river - Yard")
	route.reverse()
	await ride(route,"Yard - river - Cold Row - Flats - Rust")
	var slow:=PackedVector3Array([Vector3(-215,0,143),Vector3(-250,0,146),Vector3(-266,0,146),Vector3(-279,0,143)])
	await ride(outward.slice(0,4),"shortcut approach")
	await ride(slow,"seat clearance",2.8,.55)
	await ride(Plan.pts(Plan.LINKS[5]),"recover to intake")
	await ride(Plan.pts(Plan.LINKS[6]).slice(0,3),"loading road")
	await ride(PackedVector3Array([Vector3(43,0,355),Vector3(43,-1.1,405.5),Vector3(56,-1.1,406.8)]),"seawall clearance",3.0,.55)
	await ride(PackedVector3Array([Vector3(43,-1.1,406),Vector3(43,-.4,382),Vector3(43,0,355)]),"slow street recovery",2.8,.55)
	if not rider.is_on_floor() or absf(rider.position.y)>.25: failures+=1
	if closest_seat<.31 or closest_seat>2.5 or closest_edge<.31 or closest_edge>3.5: failures+=1
	var marked:=0
	for district in [5,6]:
		var markers:={}
		for child in city.get_children():
			for role in ["route_entry","route_exit","recovery_pad"]:
				if child.has_meta(role): markers[role+":"+str(child.get_meta(role))]=true
		for line in Plan.routes(district):
			if markers.has("route_entry:"+line.id) and markers.has("route_exit:"+line.id) and markers.has("recovery_pad:"+line.recovery): marked+=1
	if marked!=6 or Plan.DISTRICTS[5][0]!="stillwater_flats" or Plan.DISTRICTS[5][1]!="BROWNOUT FLATS": failures+=1
	print("WATERFRONT_QA marked=",marked," seat_center_clearance=",closest_seat," wall_center_clearance=",closest_edge," failures=",failures)
	quit(int(failures!=0))
