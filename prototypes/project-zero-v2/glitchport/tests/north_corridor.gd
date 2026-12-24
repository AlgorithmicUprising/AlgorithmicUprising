extends SceneTree
const Plan = preload("res://city_plan.gd")
const City = preload("res://city.tscn")
var city
var rider
var keys := {}
var portal_samples := {}
var blocked_samples := 0
var failures := 0

func _initialize(): call_deferred("run")

func press(code:Key,down:bool):
	if keys.get(code,false)==down: return
	keys[code]=down
	var event := InputEventKey.new()
	event.physical_keycode=code
	event.pressed=down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func ride(path:PackedVector3Array,label:String):
	var start := rider.position as Vector3
	for target in path:
		var reached := false
		for frame in 1800:
			var pos:Vector3=rider.position
			var delta:=target-pos
			if Vector2(delta.x,delta.z).length()<2.0:
				reached=true
				break
			var turn:=wrapf(atan2(delta.x,delta.z)-rider.heading,-PI,PI)
			press(KEY_A,turn>.025)
			press(KEY_D,turn<-.025)
			press(KEY_W,absf(turn)<.8 and rider.speed<12.0)
			press(KEY_S,absf(turn)>.5 and rider.speed>3.0)
			await physics_frame
			if pos.distance_to(rider.position)>1.0:
				push_error("Discontinuous ride at "+str(pos))
				failures+=1
				return
			if absf(pos.z+280)<5 and minf(absf(pos.x+70),absf(pos.x-88))<8:
				var mouth := "west" if pos.x<0 else "east"
				var pass_id:=mouth+" / "+label
				portal_samples[pass_id]=portal_samples.get(pass_id,0)+1
				var torso:Vector3=rider.position+Vector3.UP
				var ray:=PhysicsRayQueryParameters3D.create(city.view.global_position,torso,1)
				if not city.view.is_position_in_frustum(torso) or not city.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
					blocked_samples+=1
		if not reached:
			failures+=1
			push_error(label+" blocked at "+str(rider.position)+" heading for "+str(target))
			return
	print("KEYBOARD ",label," ",start," -> ",rider.position)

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
