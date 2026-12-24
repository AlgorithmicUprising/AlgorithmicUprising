extends SceneTree
const City = preload("res://city.tscn")
const Plan = preload("res://city_plan.gd")
var rider
var errors := 0
var held := {}
var keyboard_route := false
var gate_crossings := 0

func _initialize(): call_deferred("run")

func check(ok:bool, label:String):
	if not ok:
		errors += 1
		push_error(label)

func key(code:Key, pressed:bool):
	if held.get(code,false) == pressed: return
	held[code] = pressed
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func release_keys():
	for code in held.keys(): key(code,false)

func start(at:Vector3, heading:float):
	release_keys()
	rider.reset(at)
	rider.heading = heading
	for frame in 24: await physics_frame

# Steering and acceleration go through the normal keyboard handler.
func follow(target:Vector3) -> bool:
	for frame in 1800:
		var delta:Vector3 = target - rider.position
		if Vector2(delta.x,delta.z).length() < 2.0:
			key(KEY_A,false)
			key(KEY_D,false)
			return true
		var turn := wrapf(atan2(delta.x,delta.z)-rider.heading,-PI,PI)
		key(KEY_A,turn > .025)
		key(KEY_D,turn < -.025)
		key(KEY_W,absf(turn)<.8 and rider.speed<9.0)
		key(KEY_S,absf(turn)>.5 and rider.speed>3.0)
		var previous:Vector3 = rider.position
		await physics_frame
		if keyboard_route:
			var now:Vector3 = rider.position
			if (previous.z < 79.0) != (now.z < 79.0):
				check(absf(now.x-52.0)<8.0,"Crossed Yard boundary outside public south gate")
				gate_crossings += 1
			if (previous.x < 80.0) != (now.x < 80.0):
				check(absf(now.z-104.0)<8.0,"Crossed east boundary outside Rust Avenue")
	push_error("Failed to reach %s from %s" % [target,rider.position])
	return false

func transfer(target:float, early:float, jump:bool) -> bool:
	await start(Vector3(78,0,118),PI/2)
	var released := false
	var airborne := false
	var landed := false
	var missed_to_street := false
	var takeoff := 0.0
	var horizontal := 0.0
	for frame in 1000:
		key(KEY_W,rider.speed < target)
		if jump and not released:
			key(KEY_SPACE,rider.position.x >= 91.0)
			if rider.position.x >= 104.0-early:
				key(KEY_SPACE,false)
				released = true
		await physics_frame
		if released and not airborne and rider.velocity.y > 2.0:
			airborne = true
			takeoff = rider.speed
			horizontal = Vector2(rider.get_real_velocity().x,rider.get_real_velocity().z).length()
		if rider.is_on_floor() and rider.position.x > 109 and rider.position.y > 2.6:
			landed = true
		if not jump and rider.position.x > 104 and rider.is_on_floor() and absf(rider.position.y)<0.25:
			missed_to_street = true
			break
		if rider.position.x > 146 and rider.is_on_floor() and absf(rider.position.y)<0.25: break
	var street:bool = rider.position.x > 146 and rider.is_on_floor() and absf(rider.position.y)<0.25
	print("DOCK target=%.1f release_before_lip=%.2f speed=%.3f horizontal=%.3f roof=%s street=%s" % [target,early,takeoff,horizontal,landed,street])
	release_keys()
	if not jump:
		var escaped := missed_to_street and await follow(Vector3(125,0,118))
		print("MISSED_TRANSFER public_lane=",escaped," at=",rider.position)
		return not landed and escaped and rider.is_on_floor()
	return airborne and absf(takeoff-target)<0.25 and absf(horizontal-target)<0.4 and landed and street

func run():
	var world := City.instantiate()
	root.add_child(world)
	rider = world.player
	await start(Plan.YARD_START,0.0)
	var route := Plan.pts(Plan.LINKS[0])
	var score:int = rider.points
	keyboard_route = true
	for at in route.slice(1):
		if not await follow(at):
			check(false,"Outbound street route")
			break
	check(rider.points==score and rider.chain==0,"Street route required a trick")
	route.reverse()
	for at in route.slice(1):
		if not await follow(at):
			check(false,"Westbound street return")
			break
	check(gate_crossings==2 and rider.points==score and rider.chain==0,"Public gate round trip without a combo")
	print("PUBLIC_GATE crossings=",gate_crossings," score=",rider.points," chain=",rider.chain)
	keyboard_route = false
	for target in [10.0,12.0,15.0]:
		for early in [0.65,1.0,1.35]:
			check(await transfer(target,early,true),"Dock transfer %.1f / %.2f" % [target,early])
	# Continue from the last landing, down the return ramp and back to the Yard.
	for at in [Vector3(150,0,118),Vector3(154,0,114),Vector3(154,0,104),Plan.GLASS_ENTRY,Vector3(52,0,104),Vector3(52,0,80),Plan.SOUTH_GATE,Vector3(0,0,36),Plan.YARD_START]:
		if not await follow(at):
			check(false,"Roof-to-Yard return")
			break
	print("DOWNHILL_RETURN at=",rider.position)
	check(await transfer(10.0,0.0,false),"Miss failed to recover beneath roof")
	check(world.practice.step==world.practice.Step.FREE_SKATE,"Free skate advanced practice")
	print("RUST_AVENUE_FAILURES=",errors)
	quit(int(errors!=0))
