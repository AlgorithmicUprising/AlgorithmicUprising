extends Node
## Review stills and a short P.4 clip for the Zero cutout. Not part of the suite.

const Puppet = preload("res://scripts/story/zero_puppet.gd")
const ZERO_AT := Vector3(245.6, 1.0, -26.0)

func _ready() -> void:
	var out := OS.get_environment("AU_SHOT_DIR")
	if out == "":
		out = "/opt/cursor/artifacts"
	DirAccess.make_dir_recursive_absolute(out)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 32, 0)
	sun.light_energy = 0.85
	sun.shadow_enabled = false
	add_child(sun)
	var fill := OmniLight3D.new()
	fill.light_color = Color("f4f1ea")
	fill.light_energy = 1.4
	fill.omni_range = 8.0
	add_child(fill)
	var cam := Camera3D.new()
	cam.fov = 38.0
	add_child(cam)
	cam.current = true
	await _hq(cam, fill, out)
	var room: Node3D = load("res://districts/solar_arcade_dark/solar_arcade_dark.tscn").instantiate()
	add_child(room)
	for n in ["ZeroTorso", "ZeroArm", "Jacket", "BenchCRT", "CrtFace"]:
		var block := room.get_node_or_null(n) as Node3D
		if block != null:
			block.visible = false
	var z := Puppet.new()
	z.position = ZERO_AT
	z.rotation.y = -PI * 0.5
	room.add_child(z)
	z.stage("awake")
	z.set_patch(false)
	fill.global_position = ZERO_AT + Vector3(-1.2, 1.4, 0.4)
	await _shot(cam, ZERO_AT + Vector3(0, 0.85, 0), ZERO_AT + Vector3(-2.4, 1.35, 0.15), out + "/v2-p4-front.png")
	z.rotation.y = PI * 0.5
	await _shot(cam, ZERO_AT + Vector3(0, 0.8, 0), ZERO_AT + Vector3(-2.8, 1.25, 0.2), out + "/v2-p4-back.png")
	z.rotation.y = -PI * 0.5
	z.set_patch(true)
	await _shot(cam, ZERO_AT + Vector3(0, 0.85, 0), ZERO_AT + Vector3(-2.4, 1.35, 0.15), out + "/v2-patch-on.png")
	z.set_patch(false)
	var other := Puppet.new()
	other.position = ZERO_AT + Vector3(0.0, 0.0, 1.7)
	other.rotation.y = PI * 0.5
	room.add_child(other)
	other.stage("awake")
	await _shot(cam, ZERO_AT + Vector3(0.0, 0.8, 0.85), ZERO_AT + Vector3(-3.8, 1.45, 0.85), out + "/v2-side-by-side.png")
	other.queue_free()
	await _turn(cam, z, out + "/v2-turn-frames")
	room.queue_free()
	await _phone(out)
	get_tree().quit()

func _hq(cam: Camera3D, fill: OmniLight3D, out: String) -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	for _i in 8:
		await get_tree().process_frame
	var zero := main.get_node("WorldSim").get_node("NPCZero") as Node3D
	var at := zero.global_position + Vector3(0, 1.05, 0)
	fill.global_position = at + Vector3(0, 0.4, 1.2)
	await _shot(cam, at, zero.global_position + Vector3(0, 1.25, 2.4), out + "/v2-hq.png")
	main.queue_free()

func _phone(out: String) -> void:
	var hud: Node = load("res://scripts/story/story_hud.gd").new()
	add_child(hud)
	hud.phone_header("ZERO", "")
	hud.say_text("ZERO", "Hi. I'm Zero.", false, true)
	var face := TextureRect.new()
	face.texture = Puppet.deadpan_tex()
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.custom_minimum_size = Vector2(280, 220)
	face.position = Vector2(500, 220)
	face.size = Vector2(280, 220)
	hud.add_child(face)
	var tag := Label.new()
	tag.text = "ZERO"
	tag.position = Vector2(590, 450)
	tag.add_theme_font_size_override("font_size", 28)
	tag.add_theme_color_override("font_color", Color("e2ff3d"))
	hud.add_child(tag)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	print("screenshot ", out + "/v2-phone.png err ", image.save_png(out + "/v2-phone.png"))
	hud.queue_free()

func _turn(cam: Camera3D, z: Node3D, dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	var look := ZERO_AT + Vector3(0.0, 0.85, 0.0)
	var from := ZERO_AT + Vector3(-3.1, 1.4, 0.15)
	z.stage("awake")
	var n := 0
	for i in 40:
		z.rotation.y = -PI * 0.5 + (float(i) / 39.0) * PI
		await _frame(cam, look, from, dir, n)
		n += 1
	print("frames ", n, " ", dir)

func _frame(cam: Camera3D, at: Vector3, from: Vector3, dir: String, i: int) -> void:
	cam.current = true
	cam.position = from
	cam.look_at(at)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.save_png("%s/f%03d.png" % [dir, i])

func _shot(cam: Camera3D, at: Vector3, from: Vector3, path: String) -> void:
	cam.current = true
	cam.position = from
	cam.look_at(at)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	print("screenshot ", path, " err ", image.save_png(path))
