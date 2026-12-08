extends Node
## Rail / ledge bail recovery: after any bail the controller must return to a normal stance where Shift (kick-up / drop)
## and tricks work again. Regression for: "Fony glitches and can no longer dismount or do tricks after bailing on the rail."
## The old recovery only checked is_on_floor() on the tick bail_time hit 0, so a bail that ended in the air stayed
## trick == "bail" forever.

const Blocks = preload("res://scripts/world_blocks.gd")
const Palette = preload("res://scripts/palette.gd")

var fails: Array[String] = []

func _ready() -> void:
	await _flat_bar_stall()
	await _flat_bar_bad_angle()
	await _flat_bar_clipped()
	await _ledge_long_fall("ledge", 6.0)
	await _ledge_long_fall("rail", 6.0)
	await _bowl_coping()
	await _airborne_bail_long_fall()
	await _respawn_clears_bail()
	print("SUMMARY rail_bail_recovery failed=", fails.size())
	for item in fails:
		print("FAIL ", item)
	get_tree().quit(1 if fails.size() else 0)

func expect(cond: bool, name: String) -> void:
	if cond:
		print("ok ", name)
	else:
		fails.append(name)
		print("not ok ", name)

func frames(n: int) -> void:
	for _i in n:
		await get_tree().physics_frame

func _host() -> Node3D:
	var host := Node3D.new()
	add_child(host)
	return host

func _player(host: Node, pos: Vector3):
	var p = load("res://scenes/player.tscn").instantiate()
	p.position = pos
	host.add_child(p)
	p.skating = true
	p.external_move_active = true
	p.external_move = Vector2.ZERO
	return p

func _bar(host: Node, top: float, kind := "rail", friction := -1.0):
	var rail = load("res://scenes/grind_rail.tscn").instantiate()
	rail.length = 7.0
	rail.kind = kind
	if friction >= 0.0:
		rail.friction = friction
	rail.position = Vector3(0, top, 0)
	host.add_child(rail)
	return rail

func _wait_bail(p, n := 240) -> bool:
	for _i in n:
		await get_tree().physics_frame
		if p.trick == "bail":
			return true
	return false

func _sprite_state(p) -> String:
	var ps = p.get("painted_sprite")
	if ps == null or ps.get("anim") == null:
		return ""
	return str(ps.anim.get("visual_state"))

## After the bail: wait for him to settle (bounded), then check stance, Shift and tricks.
func _check_recovered(p, label: String) -> void:
	var settled := false
	for _i in 240:
		await get_tree().physics_frame
		if p.trick != "bail" and p.bail_time <= 0.0 and p.is_on_floor():
			settled = true
			break
	await frames(3)
	expect(settled and p.trick == "" and p.skating, "%s: bail ends in a normal stance trick=%s skating=%s floor=%s" % [label, p.trick, p.skating, p.is_on_floor()])
	expect(_sprite_state(p) != "bail", "%s: the drawing leaves the bail pose sprite=%s" % [label, _sprite_state(p)])
	p.skate_toggle_pressed()
	await frames(2)
	expect(not p.skating and p.trick == "", "%s: Shift kicks the board up after the bail skating=%s trick=%s" % [label, p.skating, p.trick])
	p.skate_toggle_pressed()
	await frames(2)
	expect(p.skating, "%s: Shift drops the board again skating=%s" % [label, p.skating])
	p.request_trick("ollie")
	var popped := false
	for _i in 30:
		await get_tree().physics_frame
		if p.trick == "crouch" or p.trick == "ollie":
			popped = true
			break
	expect(popped, "%s: Q starts an ollie after the bail trick=%s" % [label, p.trick])
	for _i in 120:
		await get_tree().physics_frame
		if p.is_on_floor() and (p.trick == "" or p.trick == "land"):
			break
	await frames(20)
	p.request_trick("flip")
	var flip := false
	for _i in 40:
		await get_tree().physics_frame
		if p.trick == "crouch" or p.trick == "flip":
			flip = true
			break
	expect(flip, "%s: the trick button path starts a kickflip after the bail trick=%s" % [label, p.trick])

func _flat_bar_stall() -> void:
	var host := _host()
	Blocks.solid(host, "Ground", Vector3(0, -0.5, 0), Vector3(60, 1, 60), Palette.GROUND)
	var rail = _bar(host, 0.30, "rail", 4.0)
	await frames(2)
	var p = _player(host, Vector3(-2.5, 0.2, 0.1))
	await frames(2)
	p.global_position = Vector3(-2.5, 0.30 + 0.06 - 0.325, 0.1)
	p.velocity = Vector3(2.4, -0.5, 0.0)
	await frames(2)
	expect(p.grind == rail, "flat bar stall: slow aligned entry locks")
	for _i in 120:
		await get_tree().physics_frame
		if p.trick == "bail":
			break
	expect(p.trick == "bail" and p.last_bail_reason == "grind_stalled" and p.grind == null, "flat bar stall: running out of speed bails reason=%s" % p.last_bail_reason)
	await _check_recovered(p, "flat bar stall")
	host.queue_free()
	await frames(2)

func _flat_bar_bad_angle() -> void:
	var host := _host()
	Blocks.solid(host, "Ground", Vector3(0, -0.5, 0), Vector3(60, 1, 60), Palette.GROUND)
	_bar(host, 0.30)
	await frames(2)
	var p = _player(host, Vector3(-1.0, 0.2, 0.1))
	await frames(2)
	p.global_position = Vector3(-1.0, 0.30 + 0.06 - 0.325, 0.1)
	p.velocity = Vector3(4.0, -1.0, -4.0)
	expect(await _wait_bail(p), "bad angle: landing on the bar at 45 deg bails reason=%s" % p.last_bail_reason)
	await _check_recovered(p, "bad angle")
	host.queue_free()
	await frames(2)

func _flat_bar_clipped() -> void:
	var host := _host()
	Blocks.solid(host, "Ground", Vector3(0, -0.5, 0), Vector3(60, 1, 60), Palette.GROUND)
	_bar(host, 0.30)
	await frames(8)
	var p = _player(host, Vector3(0.0, -0.3, -2.0))
	await frames(8)
	p.camera_yaw = PI
	p.external_move = Vector2(0, 1)
	p.velocity = Vector3(0, 0, 6.0)
	expect(await _wait_bail(p, 90) and p.last_bail_reason == "grind_clipped", "clipped: riding into the bar bails reason=%s" % p.last_bail_reason)
	p.external_move = Vector2.ZERO
	p.velocity = Vector3.ZERO
	await _check_recovered(p, "clipped")
	host.queue_free()
	await frames(2)

func _ledge_long_fall(kind: String, top: float) -> void:
	# A grindable edge high above the ground: the bail drops him for longer than the 0.6 s bail timer.
	var host := _host()
	Blocks.solid(host, "Ground", Vector3(0, -0.5, 0), Vector3(60, 1, 60), Palette.GROUND)
	_bar(host, top, kind, 4.0)
	await frames(2)
	var p = _player(host, Vector3(-2.5, top + 0.06 - 0.325, 0.1))
	await frames(1)
	p.global_position = Vector3(-2.5, top + 0.06 - 0.325, 0.1)
	p.velocity = Vector3(2.4, -0.5, 0.0)
	expect(await _wait_bail(p), "high %s: the entry bails reason=%s" % [kind, p.last_bail_reason])
	var air_after_timer := false
	for _i in 120:
		await get_tree().physics_frame
		if p.bail_time <= 0.0 and not p.is_on_floor():
			air_after_timer = true
			break
		if p.is_on_floor():
			break
	expect(air_after_timer, "high %s: the bail timer ran out while still falling" % kind)
	await _check_recovered(p, "high %s" % kind)
	host.queue_free()
	await frames(2)

func _bowl_coping() -> void:
	var host := _host()
	var bowl = preload("res://scripts/skate_bowl.gd").new()
	bowl.name = "SkateBowl"
	host.add_child(bowl)
	await frames(3)
	var east = null
	for n in bowl.find_children("CopingEast", "", true, false):
		east = n
	var p = _player(host, east.global_position + Vector3(-0.10, -0.325 + 0.03, 0.2))
	await frames(1)
	p.global_position = east.global_position + Vector3(-0.10, -0.325 + 0.03, 0.2)
	p.velocity = Vector3(0.2, -1.0, 5.5)
	expect(p.grind_check(east) == "lock", "bowl coping: air off the transition locks")
	p.grind_v = 0.2
	p._step_grind(0.05)
	expect(p.grind == null and p.trick == "bail" and p.last_bail_reason == "grind_stalled", "bowl coping: the stall bails into the bowl reason=%s" % p.last_bail_reason)
	await _check_recovered(p, "bowl coping")
	host.queue_free()
	await frames(2)

func _airborne_bail_long_fall() -> void:
	# Any bail (landing, grab) that starts high in the air: the 0.6 s timer runs out before touchdown.
	var host := _host()
	Blocks.solid(host, "Ground", Vector3(0, -0.5, 0), Vector3(60, 1, 60), Palette.GROUND)
	await frames(2)
	var p = _player(host, Vector3(10.0, 7.0, 10.0))
	await frames(1)
	p.global_position = Vector3(10.0, 7.0, 10.0)
	p.velocity = Vector3(0, 0, 0)
	p.trick = "bail"
	p.bail_time = 0.6
	p.skating = false
	p.last_bail_reason = "flip_not_caught"
	await _check_recovered(p, "airborne bail long fall")
	host.queue_free()
	await frames(2)

func _respawn_clears_bail() -> void:
	var host := _host()
	Blocks.solid(host, "Ground", Vector3(0, -0.5, 0), Vector3(60, 1, 60), Palette.GROUND)
	await frames(2)
	var p = _player(host, Vector3(10.0, 0.0, 10.0))
	p.trick = "bail"
	p.bail_time = 0.3
	p.skating = false
	p.respawn()
	expect(p.trick == "" and p.bail_time <= 0.0 and p.skating, "respawn: clears a bail trick=%s skating=%s" % [p.trick, p.skating])
	host.queue_free()
	await frames(2)
