extends Node
## Local before/after shots of Glass Row and the dark arcade. Not part of the suite.

func _ready() -> void:
	var prefix := OS.get_environment("AU_SHOT_PREFIX")
	if prefix == "":
		prefix = "/opt/cursor/artifacts/v5a"
	var light := DirectionalLight3D.new()
	light.name = "Sun"
	light.rotation_degrees = Vector3(-46, 28, 0)
	light.light_color = Color("f4f1ea")
	light.light_energy = 1.05
	light.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	add_child(light)
	var env := WorldEnvironment.new()
	env.name = "Env"
	env.environment = _dusk()
	add_child(env)
	var cam := Camera3D.new()
	cam.fov = 42.0
	add_child(cam)
	cam.current = true
	var row: Node3D = load("res://districts/glass_row_edge/glass_row_edge.tscn").instantiate()
	add_child(row)
	var train := row.get_node_or_null("MonoTrain") as Node3D
	if train != null:
		train.set_meta("hold_u", 0.48)
	# Pulled back so the skyline above the shop is in frame, same angle for before and after.
	# Eye height, so a 2.1 m door and a 1.76 m shopper share the frame with the street.
	# On the street, north of the south row, so that row does not hide the shop.
	await _shot(cam, Vector3(144.0, 3.2, 2.4), Vector3(148.0, 1.7, 10.6), prefix + "-p2-plaza.png")
	await _shot(cam, Vector3(137.2, 1.35, 2.3), Vector3(139.8, 1.45, 6.6), prefix + "-p2-door.png")
	# Three-quarter view of the teal sedan, west of the lamp so the pole stays out of the lens.
	await _shot(cam, Vector3(133.2, 1.15, 8.5), Vector3(126.4, 2.05, 13.2), prefix + "-p2-car.png")
	# Pulled back so the canyon, the rail and the craft share the frame.
	await _shot(cam, Vector3(168.0, 5.4, 9.0), Vector3(116.5, 2.7, 12.6), prefix + "-p2-block.png")
	# Side view of the train sitting on the beam.
	await _shot(cam, Vector3(151.2, 9.15, 7.4), Vector3(143.5, 6.4, 14.2), prefix + "-p2-monorail.png")
	# North-row brise-soleil, clear of the street lamp.
	await _shot(cam, Vector3(130.8, 4.5, 3.5), Vector3(140.8, 2.35, 11.6), prefix + "-p2-shades.png")
	# East of the van, in the lane, so the rear, the pipes and the sky are all in frame.
	await _shot(cam, Vector3(106.0, 1.7, 28.2), Vector3(120.5, 1.85, 30.2), prefix + "-p2-alley.png")
	# North of the garage ramp, so the ramp roof stays out of the left of the frame.
	await _shot(cam, Vector3(104.0, 1.7, 28.4), Vector3(122.0, 1.55, 26.6), prefix + "-p2-alley-wide.png")
	row.queue_free()
	light.light_energy = 0.12
	env.environment = _night()
	var room: Node3D = load("res://districts/solar_arcade_dark/solar_arcade_dark.tscn").instantiate()
	add_child(room)
	await _shot(cam, Vector3(229.0, 2.8, -40.0), Vector3(223.0, 1.7, -20.5), prefix + "-p3-room.png")
	var beam := _beam()
	if beam != null:
		room.add_child(beam)
		beam.position = Vector3(230.0, 3.2, -10.2)
		await _shot(cam, Vector3(230.0, 2.2, -14.0), Vector3(216.5, 1.65, -24.5), prefix + "-p3-sweep.png")
	await _phone_shot(room, cam, prefix)
	get_tree().quit()

func _phone_shot(room: Node3D, cam: Camera3D, prefix: String) -> void:
	var script: Script = load("res://scripts/story/p3_power_on.gd")
	if not script.has_method("phone_light"):
		return
	var pl: Node3D = load("res://scenes/player.tscn").instantiate()
	pl.position = Vector3(224.0, 0.0, -23.5)
	pl.rotation.y = 0.0
	room.add_child(pl)
	var phone := script.call("phone_light") as SpotLight3D
	pl.add_child(phone)
	phone.position = Vector3(0.16, 1.02, -0.22)
	phone.rotation = Vector3(0.18, 0.0, 0.0)
	await _shot(cam, Vector3(221.0, 1.35, -30.5), Vector3(226.6, 1.55, -22.4), prefix + "-p3-phone.png")

func _dusk() -> Environment:
	var e := Environment.new()
	var sky := Sky.new()
	var proc := ProceduralSkyMaterial.new()
	proc.sky_top_color = Color("6d4f92")
	proc.sky_horizon_color = Color("f2b07a")
	proc.ground_horizon_color = Color("e09a6a")
	proc.ground_bottom_color = Color("3a3c40")
	sky.sky_material = proc
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("e6e4de")
	e.ambient_light_energy = 0.62
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	e.fog_density = 0.0032
	e.fog_light_color = Color("c8c6c2")
	e.fog_aerial_perspective = 0.45
	e.fog_sky_affect = 0.35
	return e

func _night() -> Environment:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("07060a")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("3a2a24")
	e.ambient_light_energy = 0.35
	return e

func _beam() -> Node3D:
	if not ResourceLoader.exists("res://scripts/story/p3_power_on.gd"):
		return null
	var script: Script = load("res://scripts/story/p3_power_on.gd")
	if not script.has_method("sweep_beam"):
		return null
	return script.call("sweep_beam") as Node3D

func _shot(cam: Camera3D, at: Vector3, from: Vector3, path: String) -> void:
	cam.position = from
	cam.look_at(at)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var err := image.save_png(path)
	print("screenshot ", path, " err ", err)
