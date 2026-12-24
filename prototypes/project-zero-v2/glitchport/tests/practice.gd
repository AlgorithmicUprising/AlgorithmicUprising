extends SceneTree
const Main = preload("res://city.tscn")
var city
var p
var errors := 0
func check(ok:bool, note:String):
	print("PASS " if ok else "FAIL ",note)
	if not ok: errors += 1

func _initialize(): call_deferred("run")

func skate(push:float,jump:bool=false):
	await physics_frame
	p.skate(1.0/60.0,push,0,0,jump,false,false)
	city.practice.update(p)

func press(code:Key):
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = true
	city._unhandled_input(e)

func run():
	city = Main.instantiate()
	root.add_child(city)
	p = city.player
	p.drive_input = false
	var mission = city.practice
	check(mission.step == mission.Step.FREE_SKATE,"Free skate starts without campaign progress")
	press(KEY_ENTER)
	for frame in range(100): await skate(1.0)
	check(mission.step == mission.Step.OLLIE,"Real push advances practice")
	for frame in range(20): await skate(0.1,true)
	for frame in range(100): await skate(0.1)
	check(mission.step == mission.Step.GATE,"Real ollie lands and advances practice")
	press(KEY_T)
	check(p.position.distance_to(mission.YARD) < 0.25 and mission.step == mission.Step.GATE,"Retry keeps earned progress")
	for waypoint in [Vector3(0,0,36), mission.GATE, Vector3(52,0,104), mission.GLASS]:
		for frame in range(1200):
			var delta:Vector3 = waypoint-p.position
			if Vector2(delta.x,delta.z).length() < 3.0: break
			p.heading = atan2(delta.x,delta.z)
			await skate(1.0)
		check(p.position.distance_to(waypoint) < 4.0,"Reached street waypoint %s" % waypoint)
		if waypoint == mission.GATE:
			p.position.y = -13
			await skate(0.0)
			check(p.position.distance_to(mission.GATE) < 0.5 and mission.step == mission.Step.GLASS,"Fall recovers at gate")
	check(mission.step == mission.Step.COMPLETE,"Glass Row reached on existing street collision")
	press(KEY_ENTER)
	check(mission.step == mission.Step.PUSH,"Completed practice can restart")
	print("PRACTICE_FAILURES=",errors)
	quit(int(errors != 0))
