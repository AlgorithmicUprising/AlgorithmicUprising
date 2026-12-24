extends SceneTree
const Plan = preload("res://city_plan.gd")
const City = preload("res://city.tscn")
var city
var rider
var keys := {}
var failures := 0

func press(code:Key,down:bool):
	if keys.get(code,false)==down: return
	keys[code]=down
	var event := InputEventKey.new()
	event.physical_keycode=code
	event.pressed=down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func ride(path:PackedVector3Array,label:String, speed_limit:=12.0, tolerance:=2.0):
	var start := rider.position as Vector3
	for target in path:
		var reached := false
		for frame in 1800:
			var pos:Vector3=rider.position
			var delta:=target-pos
			if Vector2(delta.x,delta.z).length()<tolerance:
				reached=true
				break
			var turn:=wrapf(atan2(delta.x,delta.z)-rider.heading,-PI,PI)
			press(KEY_A,turn>.025)
			press(KEY_D,turn<-.025)
			press(KEY_W,absf(turn)<.8 and rider.speed<speed_limit)
			press(KEY_S,(absf(turn)>.5 and rider.speed>3.0) or rider.speed>speed_limit+.2)
			await physics_frame
			if pos.distance_to(rider.position)>1.0:
				push_error("Discontinuous ride at "+str(pos))
				failures+=1
				return
			observe(pos,label)
		if not reached:
			failures+=1
			push_error(label+" blocked at "+str(rider.position)+" heading for "+str(target))
			return
	print("KEYBOARD ",label," ",start," -> ",rider.position)

func observe(_position:Vector3,_label:String):
	pass
