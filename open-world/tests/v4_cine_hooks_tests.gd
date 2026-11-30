extends RefCounted
## V4: MOVE, ANIM, LOOK, and FX are cinematic ops. A missing target does not move the shot.
## The hosted videos stay the played cuts. These hooks are for the caption player.

const Player = preload("res://scripts/story/cinematic.gd")

var t: Node

func run(host: Node) -> void:
	t = host
	var dressing := Node3D.new()
	t.add_child(dressing)
	var player := Node3D.new()
	player.name = "Fony"
	player.position = Vector3(2, 0, 0)
	dressing.add_child(player)
	var prop := Node3D.new()
	prop.name = "Beacon"
	prop.position = Vector3(4, 0, 1)
	dressing.add_child(prop)
	var story := Node.new()
	story.set_script(load("res://tests/v4_host.gd"))
	t.add_child(story)
	story.player = player
	story.dressing = dressing
	story.sfx = story
	var cine := Player.new()
	cine.host = story
	cine.id = "hook"
	t.add_child(cine)
	cine._run(["MOVE", "Beacon", [1, 2, 3], 0])
	t.expect(prop.position.distance_to(Vector3(1, 2, 3)) < 0.01, "MOVE: a named node snaps to the point")
	cine._run(["MOVE", "Nobody", [9, 9, 9], 0])
	t.expect(prop.position.distance_to(Vector3(1, 2, 3)) < 0.01, "MOVE: a missing name is a no-op")
	cine._run(["LOOK", "Beacon"])
	t.expect(cine.camera != null and cine.shot == "cam", "LOOK: the cinematic camera frames the node")
	cine._run(["LOOK", "Nobody"])
	t.expect(cine.shot == "cam", "LOOK: a missing name leaves the camera where it was")
	cine._run(["ANIM", "zero", "awake"])
	t.expect(story.anim_pose == "", "ANIM: no puppet yet, so the pose is not invented")
	var puppet := Node3D.new()
	puppet.set_script(load("res://tests/v4_puppet.gd"))
	var power := Node.new()
	power.set_script(load("res://tests/v4_power.gd"))
	t.add_child(power)
	power.zero = puppet
	story.power = power
	cine._run(["ANIM", "zero", "awake"])
	t.expect(puppet.get("posed") == "awake", "ANIM: zero stages when the puppet is in the room")
	cine._run(["FX", "chime"])
	t.expect(story.cues.has("chime"), "FX: a synthesized cue plays")
	t.expect(cine.ran.has("hook:MOVE") and cine.ran.has("hook:LOOK") and cine.ran.has("hook:ANIM") and cine.ran.has("hook:FX"), "hooks: every op is recorded")
	dressing.queue_free()
	story.queue_free()
	cine.queue_free()
