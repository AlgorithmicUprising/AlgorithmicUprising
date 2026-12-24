extends Node
# Used only by a disposable benchmark project. Physics follows the ordinary keyboard controller.
var city = preload("res://city.tscn").instantiate()
var frames: Array[float] = []
var worst_ms := 0.0
var worst_tick := 0
var worst_speed := 0.0
var worst_z := 0.0
var last := 0
var tick := 0
var crossed := false
var crossing_speed := 0.0
var held := {}
var done := false

func _ready():
	get_window().content_scale_size=Vector2i(1920,1080)
	get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT
	add_child(city)
	var rider = city.player
	if not rider._model or not rider._animation or not rider._animation.has_animation("Kickflip"):
		push_error("Approved animated Fony missing")
		get_tree().quit(2)
		return
	# Repeatable rolling start on the public south gate approach.
	rider.reset(Vector3(52,0,44))
	rider.heading=0
	await RenderingServer.frame_post_draw
	last=Time.get_ticks_usec()
	print("PROBE_READY ",JSON.stringify({"engine_ms":last/1000.0,"size":str(get_viewport().get_texture().get_size()),"adapter":RenderingServer.get_video_adapter_name(),"renderer":RenderingServer.get_current_rendering_method()}))

func key(code:Key,down:bool):
	if held.get(code,false)==down: return
	held[code]=down
	var e:=InputEventKey.new()
	e.physical_keycode=code
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func _physics_process(_dt):
	if not last or done: return
	tick+=1
	var rider=city.player
	key(KEY_W,rider.position.z<90)
	key(KEY_S,rider.position.z>=90)
	key(KEY_F,tick==45)
	if not crossed and rider.position.z>=60:
		crossed=true
		crossing_speed=rider.speed

func _process(_dt):
	if not last or done: return
	var now:=Time.get_ticks_usec()
	var interval := (now-last)/1000.0
	frames.append(interval)
	if interval>worst_ms:
		worst_ms=interval
		worst_tick=tick
		worst_speed=city.player.speed
		worst_z=city.player.position.z
	last=now
	if tick<360: return
	done=true
	frames.sort()
	print("PROBE_RESULT ",JSON.stringify({"p95_ms":frames[ceili(frames.size()*.95)-1],"worst_ms":frames[-1],"worst_tick":worst_tick,"worst_speed":worst_speed,"worst_z":worst_z,"samples":frames.size(),"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"speed":crossing_speed,"score":city.player.points}))
	if not OS.has_feature("web"): get_tree().quit()
