extends "res://tests/keyboard_ride.gd"
var portal_samples := {}
var blocked_samples := 0

func _initialize(): call_deferred("run")

func observe(pos:Vector3,label:String):
	if absf(pos.z+280)<5 and minf(absf(pos.x+70),absf(pos.x-88))<8:
		var mouth := "west" if pos.x<0 else "east"
		var pass_id:=mouth+" / "+label
		portal_samples[pass_id]=portal_samples.get(pass_id,0)+1
		var torso:Vector3=rider.position+Vector3.UP
		var ray:=PhysicsRayQueryParameters3D.create(city.view.global_position,torso,1)
		if not city.view.is_position_in_frustum(torso) or not city.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			blocked_samples+=1

func run():
	city=City.instantiate()
	root.add_child(city)
	rider=city.player
	var station:=Plan.pts(Plan.LINKS[2])
	var hill:=Plan.pts(Plan.LINKS[3])
	var tunnel:=station.duplicate()
	tunnel.append_array(hill.slice(1))
	var bypass:=station.slice(0,1)
	bypass.append_array(Plan.pts(Plan.BYPASSES[0]))
	bypass.append_array(hill.slice(4))
	rider.reset(station[0])
	for frame in 30: await physics_frame
	for path in [tunnel,bypass]:
		var label:="tunnel" if path==tunnel else "surface"
		await ride(path,label+" to Mast")
		var back:PackedVector3Array=path.duplicate()
		back.reverse()
		await ride(back,label+" to Spokes")
	for code in keys.keys(): press(code,false)
	if portal_samples.size()!=4 or blocked_samples>0: failures+=1
	var entries := {}
	var exits := {}
	var pads := {}
	for sign_node in city.get_children():
		if sign_node.has_meta("recovery_pad"): pads[sign_node.get_meta("recovery_pad")] = true
		if sign_node.has_meta("route_entry"): entries[sign_node.get_meta("route_entry")] = true
		if sign_node.has_meta("route_exit"): exits[sign_node.get_meta("route_exit")] = true
	var verified := 0
	for district in [2,3,4]:
		var anchors:=Plan.district_anchors(district)
		for route in Plan.routes(district):
			if entries.has(route.id) and exits.has(route.id) and anchors.has(route.recovery) and pads.has(route.recovery):
				verified+=1
	if verified!=9: failures+=1
	print("NORTH_MARKED_LINES=",verified)
	print("NORTH_QA samples=",portal_samples," occluded=",blocked_samples," failures=",failures)
	quit(int(failures!=0))
