extends SceneTree

const Animator = preload("res://scripts/fony_sprite_anim.gd")
var failures := 0

func _check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _context(deg: float, horizontal: float = 4.0) -> Dictionary:
	var a := deg_to_rad(deg)
	return {
		"camera_x": horizontal * sin(a), "camera_z": -horizontal * cos(a),
		"origin_x": 0.0, "origin_z": 0.0, "facing_yaw": 0.0,
		"skating": true, "on_floor": true, "speed": 4.0,
	}

func _init() -> void:
	var raw = Animator.new()
	var stable = Animator.new()
	stable.stabilize_view = true
	var jitter_raw := 0
	var jitter_stable := 0
	for i in range(8):
		var angle := 22.5 + 45.0 * i
		var below: String = Animator.DIRS[i]
		var above: String = Animator.DIRS[(i + 1) % 8]
		stable._dir(_context(angle - 10.0))
		var last_raw: String = raw._dir(_context(angle - 0.2))
		var last_stable: String = stable._dir(_context(angle - 0.2))
		for tick in range(1, 60):
			var q := angle + (0.2 if tick % 2 else -0.2)
			var a: String = raw._dir(_context(q))
			var b: String = stable._dir(_context(q))
			jitter_raw += int(a != last_raw)
			jitter_stable += int(b != last_stable)
			last_raw = a
			last_stable = b
		_check(stable._dir(_context(angle + 3.8)) == below, "hold lower facing %d" % i)
		_check(stable._dir(_context(angle + 4.2)) == above, "switch forward %d" % i)
		_check(stable._dir(_context(angle - 3.8)) == above, "hold higher facing %d" % i)
		_check(stable._dir(_context(angle - 4.2)) == below, "switch backward %d" % i)
	_check(jitter_raw == 472 and jitter_stable == 0, "raw/stable boundary count")
	for sign in [1.0, -1.0]:
		var orbit = Animator.new()
		orbit.stabilize_view = true
		var previous: String = orbit._dir(_context(0))
		var distinct := {previous: true}
		var changes := 0
		for step in range(1, 361):
			var direction: String = orbit._dir(_context(float(step) * sign))
			changes += int(direction != previous)
			distinct[direction] = true
			previous = direction
		_check(changes == 8 and distinct.size() == 8, "slow orbit retains all eight facings")
	_check(stable._dir(_context(180.0)) == "back", "fast turn skips to the nearest view")
	_check(stable._dir(_context(0.0, 0.0)) == "back", "directly overhead retains the last facing")
	_check(stable._dir(_context(179.0)) == "back" and stable._dir(_context(-179.0)) == "back", "back seam")
	var first = Animator.new()
	first.stabilize_view = true
	_check(first._dir(_context(30.0, 0.0)) == "front", "deterministic overhead initialization")
	var actual = Animator.new()
	actual.stabilize_view = true
	var c := _context(20)
	c.merge({"trick": "flip", "flip_turns": 0.63, "on_floor": false}, true)
	actual.step(0.0, c)
	var flip_before: String = actual.clip
	var progress_before := int(actual.frame_index)
	c.merge(_context(35), true)
	c.merge({"trick": "flip", "flip_turns": 0.63, "on_floor": false}, true)
	actual.step(0.0, c)
	_check(flip_before == "kickflip_front" and actual.clip == "kickflip_right", "actual kickflip switches to another clip")
	_check(int(actual.frame_index) == progress_before and int(actual.frame_index) > 0, "actual kickflip does not restart")
	_check(actual._resolve("kickflip", "front_left") == "kickflip_left", "left fallback stays on its own side")
	var g := _context(110)
	g.merge({"grind": true, "grind_t": 0.8, "grind_trick": "5050"}, true)
	actual.step(0.0, g)
	var old_grind: String = actual.clip
	var grind_frame := int(actual.frame_index)
	g.merge(_context(126), true)
	actual.step(0.0, g)
	_check(old_grind != actual.clip and actual.clip.begins_with("grind_"), "actual rear-quarter grind changes views")
	_check(grind_frame == int(actual.frame_index) and grind_frame > 0, "actual grind keeps its hold timing")
	var clock = Animator.new()
	clock.stabilize_view = true
	clock._loaded = true
	clock.clips = {
		"cruise_front": {"frames": [{},{},{},{}], "fps": 4.0, "loop": true},
		"cruise_front_right": {"frames": [{},{},{},{},{},{},{},{}], "fps": 12.0, "loop": true},
	}
	clock.step(1.5, _context(20))
	clock.step(0.0, _context(30))
	_check(clock.frame_index == 4 and is_equal_approx(clock.clip_time, 1.0 / 3.0), "normalized clock remaps a loop cycle across differing clips")
	print("PZ01A raw=%d/472 stable=%d/472 failures=%d" % [jitter_raw, jitter_stable, failures])
	quit(1 if failures else 0)
