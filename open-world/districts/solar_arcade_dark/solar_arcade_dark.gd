extends Node3D
## Solar Arcade, dark (Act I M4, Nov 20 2026): the arcade interior for MISSION P.3 Power On. Ships in its own pack
## (build/web/districts/solar_arcade_dark.pck), never in index.pck; built in code from main-pack blocks so it stays tiny.
## World coordinates (registry origin 0, 0, 0), off to the east of the map (x 212 .. 248, z -42 .. -10), reached only
## by the story's fade at the arcade's side door. Ground y = 0.
##
## Dark, hot, dusty: rows of dead cabinets under sheets, the token counter, light shafts through broken roof panels,
## the workbench at the back with Zero's parts and the window CRT wired into the torso, and the breaker box on the
## west wall ("DO NOT RECONNECT – IT TALKS."). Three fuse spots: a cabinet's coin box (north row), a toolbox under the
## workbench, and the light fixture over the tall cabinet by the south windows (climb the toppled cabinet leaning on it).
## p3_power_on.gd lights it up when the breaker is thrown.

const Blocks = preload("res://scripts/world_blocks.gd")
const Kit = preload("res://scripts/story/act1_kit.gd")
const Palette = preload("res://scripts/palette.gd")
const SHEET_ART := preload("res://districts/solar_arcade_dark/art/sheet_cabinet.png")
const FUSE_ART := preload("res://districts/solar_arcade_dark/art/fuse.png")
const WALL_ART := preload("res://districts/solar_arcade_dark/art/arcade_wall.png")
const POSTER := preload("res://districts/solar_arcade_dark/art/arcade_poster.png")
const CRATE := preload("res://districts/solar_arcade_dark/art/crate_face.png")
const MOTE := preload("res://districts/solar_arcade_dark/art/mote.png")

const DUST := Color("4a3f3a")
const WALL := Color("2e2826")
const SHEET := Color("b9b2a6")
const LIME := Color("c6ff3d")
const COIN_BOX := Vector3(230.0, 0.7, -39.35)
const TOOLBOX := Vector3(243.4, 0.25, -24.0)
const FIXTURE := Vector3(236.0, 2.75, -12.6)
const BREAKER := Vector3(212.75, 1.5, -34.0)

func _ready() -> void:
	set_meta("district_id", "solar_arcade_dark")
	_shell()
	_cabinets()
	_counter()
	_bench()
	_climb()
	_breaker()
	_fuses()
	_dark_light()
	_act1()

func _shell() -> void:
	Blocks.solid(self, "Floor", Vector3(230.0, -0.5, -26.0), Vector3(38.0, 1.0, 34.0), DUST, Vector3.ZERO, 0.04)
	Blocks.solid(self, "WallWest", Vector3(212.0, 3.0, -26.0), Vector3(0.5, 6.0, 34.0), WALL)
	Blocks.solid(self, "WallEast", Vector3(248.0, 3.0, -26.0), Vector3(0.5, 6.0, 34.0), WALL)
	Blocks.solid(self, "WallNorth", Vector3(230.0, 3.0, -42.0), Vector3(36.5, 6.0, 0.5), WALL)
	Blocks.solid(self, "WallSouth", Vector3(230.0, 3.0, -10.0), Vector3(36.5, 6.0, 0.5), WALL)
	for wall_name in ["WallWest", "WallEast", "WallNorth", "WallSouth"]:
		_paint_body(get_node(wall_name), WALL_ART)
	# the roof: solar panels, closed (no sky gets in); the two broken ones only let a thin haze of dust-light through
	for i in 6:
		var x := 215.0 + i * 6.0
		Blocks.visual(self, "RoofPanel%d" % i, Vector3(x, 6.1, -26.0), Vector3(6.0, 0.2, 34.0), Color("14181e"))
		if i == 2 or i == 4:
			var shaft := Blocks.visual(self, "LightShaft%d" % i, Vector3(x, 3.0, -26.0), Vector3(2.6, 6.0, 2.6), Color(1.0, 0.86, 0.6))
			shaft.material_override = _haze(Color(1.0, 0.72, 0.42, 0.16))
			shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var core := Blocks.visual(shaft, "Core", Vector3.ZERO, Vector3(0.32, 5.7, 0.32), Color("fff2d2"))
			core.material_override = _haze(Color(1.0, 0.8, 0.46, 0.16))
			core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			shaft.add_child(_dust("ShaftDust", 28, Vector3(0.9, 2.4, 0.9), Color(1.0, 0.82, 0.5, 0.75)))
	# the side door (west end of the south wall) and the dirty south windows the sweep light passes along
	Blocks.visual(self, "SideDoor", Vector3(214.6, 1.2, -10.3), Vector3(1.8, 2.4, 0.1), Color("3a2f2a"))
	for i in 5:
		var window := Blocks.visual(self, "Window%d" % i, Vector3(220.0 + i * 6.0, 3.2, -10.28), Vector3(3.6, 1.4, 0.06), Color("5d6a70"))
		window.material_override = _glow(Color("c4b39a"), 0.55)
		_lamp("WindowGlow%d" % i, Vector3(220.0 + i * 6.0, 2.4, -12.2), Color("ffd2a8"), 0.85, 8.0)
	for i in 4:
		var nx := 218.0 + float(i) * 7.0
		var pane := Blocks.visual(self, "NorthPane%d" % i, Vector3(nx, 3.5, -41.68), Vector3(2.4, 1.15, 0.05), Color("1a2420"))
		pane.material_override = _glow(Color("8aa56a") if i % 2 == 0 else Color("c4a06a"), 0.45)
		_lamp("NorthSpill%d" % i, Vector3(nx, 2.5, -39.2), Color("d8e0b0"), 0.7, 8.0)
	var neon := Blocks.visual(self, "NeonRemnant", Vector3(232.0, 4.35, -41.64), Vector3(2.2, 0.07, 0.05), Color("e2ff3d"))
	neon.material_override = _glow(Color("e2ff3d"), 2.2)
	var neon_red := Blocks.visual(self, "NeonRemnantRed", Vector3(232.0, 4.15, -41.64), Vector3(1.4, 0.05, 0.05), Color("e10600"))
	neon_red.material_override = _glow(Color("e10600"), 1.6)
	_lamp("NeonSpill", Vector3(232.0, 3.4, -39.6), Color("e8f0a0"), 0.55, 6.0)
	var sign := Blocks.label(self, "SOLAR ARCADE", Vector3(230.0, 4.8, -41.55), Color("e10600"), 64)
	sign.name = "ArcadeSign"
	sign.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	sign.outline_size = 0
	_back_wall()
	_room_props()
	add_child(_dust("RoomDust", 64, Vector3(8.0, 2.2, 10.0), Color(0.85, 0.7, 0.5, 0.45), Vector3(228.0, 2.4, -28.0)))

func _cabinets() -> void:
	# the north row under dust sheets; the one at x 230 has its coin box hanging open
	for i in 7:
		var x := 221.0 + i * 3.0
		var cab := Blocks.solid(self, "Cabinet%d" % i, Vector3(x, 0.95, -40.6), Vector3(1.3, 1.9, 1.2), Color("2c2826"))
		cab.set_meta("sheet", true)
		_hide_box(cab)
		_cloth(cab)
		_hide_box(cab)
		_sheet_cutout("SheetArt" if i == 0 else "SheetArtN%d" % i, Vector3(x, 0.0, -39.9))
		var glow := Blocks.visual(self, "CabinetGlow%d" % i, Vector3(x, 1.3, -39.98), Vector3(0.9, 0.7, 0.02), Color("101010"))
		glow.set_meta("glow", true)
	Blocks.visual(self, "CoinBoxDoor", Vector3(230.0, 0.6, -39.9), Vector3(0.5, 0.35, 0.05), Color("8a7a52"))
	# a second row mid-floor (west half), out of the walking lanes
	for i in 3:
		var mid := Blocks.solid(self, "CabinetMid%d" % i, Vector3(222.0 + i * 3.0, 0.95, -30.5), Vector3(1.3, 1.9, 1.2), Color("2c2826"))
		mid.set_meta("sheet", true)
		_cloth(mid)
		_hide_box(mid)
		_sheet_cutout("SheetArtM%d" % i, Vector3(222.0 + i * 3.0, 0.0, -29.8))

func _counter() -> void:
	Blocks.solid(self, "TokenCounter", Vector3(218.0, 0.55, -17.5), Vector3(4.0, 1.1, 1.0), Color("5a3f2c"))
	var t := Blocks.label(self, "TOKENS", Vector3(218.0, 1.25, -16.95), Color("e2ff3d"), 30)
	t.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	t.outline_size = 0
	t.name = "TokenSign"

func _bench() -> void:
	Blocks.solid(self, "Workbench", Vector3(245.6, 0.5, -26.0), Vector3(2.4, 1.0, 5.0), Color("6b4c34"))
	Blocks.visual(self, "ZeroTorso", Vector3(245.8, 1.45, -26.6), Vector3(0.9, 0.9, 0.6), Color("7b7f84"))
	Blocks.visual(self, "ZeroArm", Vector3(245.4, 1.1, -24.6), Vector3(1.2, 0.18, 0.18), Color("8c9096"))
	Blocks.visual(self, "Jacket", Vector3(245.8, 1.2, -27.4), Vector3(0.9, 0.12, 0.8), Color("2a1d17"))
	var crt := Blocks.visual(self, "BenchCRT", Vector3(245.8, 2.15, -26.6), Vector3(0.7, 0.55, 0.55), Color("1b2a1b"))
	crt.name = "BenchCRT"
	var face := Blocks.label(self, "o   o\n\\___/", Vector3(245.45, 2.15, -26.6), Color(0.78, 1.0, 0.24, 0.35), 26)
	face.name = "CrtFace"
	face.rotation.y = -PI * 0.5
	Blocks.visual(self, "Toolbox", TOOLBOX + Vector3(0.6, 0.0, 0.0), Vector3(0.7, 0.4, 0.4), Color("8b1d1d"))
	Blocks.visual(self, "BenchDrawerL", Vector3(245.55, 0.55, -24.2), Vector3(0.08, 0.28, 1.3), Color("4a3424"))
	Blocks.visual(self, "BenchDrawerR", Vector3(245.55, 0.55, -27.6), Vector3(0.08, 0.28, 1.3), Color("3e2c20"))
	var coil := MeshInstance3D.new()
	coil.name = "CableCoil"
	var torus := TorusMesh.new()
	torus.inner_radius = 0.1
	torus.outer_radius = 0.22
	coil.mesh = torus
	coil.position = Vector3(245.2, 1.15, -23.6)
	coil.rotation.y = 0.4
	coil.material_override = Blocks.cel(Color("2a2624"), 3.0, 0.04)
	add_child(coil)
	var shade := Blocks.visual(self, "BenchShade", Vector3(244.6, 2.55, -24.2), Vector3(0.42, 0.16, 0.42), Color("c47a3a"))
	shade.material_override = _haze(Color(1.0, 0.62, 0.28, 0.85))

func _climb() -> void:
	# the tall cabinet under the light fixture, and the toppled one leaning on it (walk up it)
	var tall := Blocks.solid(self, "TallCabinet", Vector3(236.0, 0.8, -12.6), Vector3(2.0, 1.6, 1.6), Color("2c2826"))
	tall.set_meta("sheet", true)
	_cloth(tall)
	_hide_box(tall)
	_sheet_cutout("SheetArtTall", Vector3(236.0, 0.0, -11.7))
	var ramp := Blocks.add_slope(self, "ToppledCabinet", Vector3(236.0, 0.0, -18.6), Vector3(236.0, 1.6, -13.4), 1.6, Color("3a342f"))
	for child in ramp.get_children():
		if child is MeshInstance3D:
			(child as MeshInstance3D).material_override = Blocks.cel(Color("3a342f"), 3.0, 0.2)
	# The walk-up stays the slope. The shell is the cabinet at the high end, not a slab through the ramp.
	Blocks.visual(ramp, "CabinetShell", Vector3(0.0, 0.85, 2.15), Vector3(1.45, 0.55, 1.15), SHEET)
	Blocks.visual(self, "LightFixture", FIXTURE + Vector3(0.0, 0.45, 0.0), Vector3(1.6, 0.12, 0.4), Color("9a9a90"))
	Blocks.visual(self, "FixtureChain", FIXTURE + Vector3(0.0, 1.6, 0.0), Vector3(0.04, 2.2, 0.04), Color("5a5a52"))

func _breaker() -> void:
	Blocks.visual(self, "BreakerBox", BREAKER, Vector3(0.3, 1.2, 0.9), Color("6e5a3a"))
	# the lever sits low on the box, under the hand-lettered warning (it used to cover "IT TALKS")
	var lever := Blocks.visual(self, "BreakerLever", BREAKER + Vector3(0.22, -0.48, 0.0), Vector3(0.12, 0.34, 0.12), Color("a33"))
	lever.name = "BreakerLever"
	# the hand-lettered warning, fixed flat on the box (not a billboard) and small enough to read whole on screen
	var l := Blocks.label(self, "DO NOT RECONNECT\n- IT TALKS.", BREAKER + Vector3(0.17, 0.0, 0.0), Color("d8d0b0"), 32)
	l.name = "BreakerLabel"
	l.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	l.rotation.y = PI * 0.5
	l.pixel_size = 0.0055
	l.outline_size = 6
	for i in 3:
		var slot := Blocks.visual(self, "FuseSlot%d" % i, BREAKER + Vector3(0.18, 0.44, -0.25 + i * 0.25), Vector3(0.06, 0.14, 0.12), Color("151515"))
		slot.set_meta("slot", i)

func _fuses() -> void:
	for spec in [["FuseCoinBox", COIN_BOX], ["FuseToolbox", TOOLBOX + Vector3(0.0, 0.3, 0.0)], ["FuseFixture", FIXTURE]]:
		var f := Blocks.visual(self, str(spec[0]), spec[1], Vector3(0.12, 0.22, 0.12), Color("e0b040"))
		f.name = str(spec[0])
		var tube := CylinderMesh.new()
		tube.top_radius = 0.045
		tube.bottom_radius = 0.045
		tube.height = 0.22
		f.mesh = tube
		var hide := StandardMaterial3D.new()
		hide.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		hide.albedo_color = Color(0, 0, 0, 0)
		hide.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		f.material_override = hide
		Blocks.visual(f, "Cap", Vector3(0.0, 0.1, 0.0), Vector3(0.07, 0.035, 0.07), Color("c8c8c4"))
		var cap := f.get_node("Cap") as MeshInstance3D
		if cap != null:
			cap.visible = false
		var art := Sprite3D.new()
		art.name = "Art"
		art.texture = FUSE_ART
		art.pixel_size = 0.28 / float(FUSE_ART.get_height())
		art.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		art.shaded = false
		art.double_sided = true
		art.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		art.alpha_scissor_threshold = 0.3
		art.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		art.modulate = Color(0.85, 0.8, 0.7)
		f.add_child(art)

func _dark_light() -> void:
	# moody practicals: no fill from the sky, only what is in the room
	_lamp("DimFill", Vector3(230.0, 4.2, -26.0), Color("ffc09a"), 2.1, 34.0)
	_lamp("NorthFill", Vector3(230.0, 2.8, -36.0), Color("ffb080"), 0.7, 16.0)
	_lamp("ExitGlow", Vector3(214.6, 2.8, -11.0), Color("ff2a1a"), 0.9, 6.0)
	var exit := Blocks.label(self, "EXIT", Vector3(214.6, 2.75, -10.4), Color("ff3a2a"), 40)
	exit.name = "ExitSign"
	exit.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	exit.rotation.y = PI
	exit.pixel_size = 0.008
	_lamp("CrtGlow", Vector3(245.0, 2.2, -26.6), Color("c6ff3d"), 1.1, 7.0)
	_lamp("BenchLamp", Vector3(244.6, 2.8, -24.2), Color("ffb36b"), 0.7, 5.0)
	_lamp("BreakerGlow", BREAKER + Vector3(1.4, 0.9, 0.0), Color("ffcf8a"), 0.45, 4.5)
	_lamp("ShaftPool2", Vector3(227.0, 1.2, -26.0), Color("ffcf8a"), 1.15, 9.0)
	_lamp("ShaftPool4", Vector3(239.0, 1.2, -26.0), Color("ffcf8a"), 1.15, 9.0)
	_lamp("Emergency", Vector3(230.0, 0.4, -14.0), Color("ff2a1a"), 0.45, 10.0)
	_lamp("CounterGlow", Vector3(218.0, 1.6, -16.4), Color("6a8cff"), 0.25, 4.0)

func _lamp(n: String, at: Vector3, c: Color, energy: float, r: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.name = n
	l.position = at
	l.light_color = c
	l.light_energy = energy
	l.omni_range = r
	add_child(l)
	return l

## A dust sheet over a cabinet. The cabinet collision is unchanged.
func _hide_box(body: Node) -> void:
	for ch in body.get_children():
		if ch is MeshInstance3D and str(ch.name) != "SheetArt":
			(ch as MeshInstance3D).visible = false

func _sheet_cutout(node_name: String, at: Vector3) -> void:
	var s := Sprite3D.new()
	s.name = node_name
	s.texture = SHEET_ART
	s.pixel_size = 1.85 / float(SHEET_ART.get_height())
	s.position = at + Vector3(0, 0.92, 0)
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.shaded = false
	s.double_sided = true
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.alpha_scissor_threshold = 0.35
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	s.modulate = Color(0.62, 0.56, 0.48)
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(s)

func _cloth(body: Node3D) -> void:
	Blocks.visual(body, "Cloth", Vector3(0.0, 0.12, 0.0), Vector3(1.42, 2.05, 1.32), SHEET)
	Blocks.visual(body, "ClothSide", Vector3(0.62, -0.15, 0.05), Vector3(0.08, 1.35, 1.05), SHEET.darkened(0.16))
	_cloth_fold(body)

func _cloth_fold(body: Node3D) -> void:
	var fold := Blocks.visual(body, "ClothFold", Vector3(0.0, -0.55, 0.62), Vector3(1.2, 0.55, 0.06), SHEET.darkened(0.12))
	fold.rotation.x = -0.35

func _back_wall() -> void:
	# The north wall is the back of the room. Wordless posters, conduit, a shelf. No new names.
	_poster("PosterNorth", Vector3(224.2, 3.7, -41.7), Vector2(1.15, 1.55))
	_poster("PosterNorthB", Vector3(234.6, 3.9, -41.7), Vector2(1.05, 1.4))
	_poster("PosterEast", Vector3(247.68, 3.3, -30.0), Vector2(1.1, 1.45), PI * 0.5)
	_cyl("BackConduit", Vector3(230.0, 5.35, -41.72), 0.045, 28.0, Vector3(0.0, 0.0, PI * 0.5), Color("4a433c"))
	for i in 5:
		_cyl("DropWire%d" % i, Vector3(218.0 + i * 5.5, 4.3, -41.68), 0.02, 1.8, Vector3.ZERO, Color("2e2a28"))
	Blocks.visual(self, "BackShelf", Vector3(241.2, 2.55, -41.62), Vector3(2.4, 0.08, 0.32), Color("5a4030"))
	var box := Blocks.visual(self, "ShelfCrate", Vector3(240.7, 2.82, -41.55), Vector3(0.42, 0.38, 0.32), Color("7a5340"))
	box.material_override = Blocks.cel_textured(Color.WHITE, CRATE, 3.0, 0.08)
	Blocks.visual(self, "ShelfSpool", Vector3(241.7, 2.78, -41.55), Vector3(0.28, 0.28, 0.28), Color("6a3030"))

func _room_props() -> void:
	var a := Blocks.visual(self, "FloorCrate", Vector3(224.4, 0.32, -24.2), Vector3(0.64, 0.64, 0.64), Color("6a4a34"))
	a.material_override = Blocks.cel_textured(Color(0.7, 0.64, 0.56), CRATE, 3.0, 0.1)
	var b := Blocks.visual(self, "FloorCrateB", Vector3(232.6, 0.28, -27.4), Vector3(0.55, 0.55, 0.55), Color("5c4030"))
	b.material_override = Blocks.cel_textured(Color(0.62, 0.56, 0.5), CRATE, 3.0, 0.1)
	Blocks.visual(self, "CableRun", Vector3(229.0, 0.04, -23.5), Vector3(3.2, 0.03, 0.08), Color("1a1816"))
	Blocks.visual(self, "Stool", Vector3(243.2, 0.28, -22.8), Vector3(0.42, 0.46, 0.42), Color("3a3028"))
	_poster("PosterSouth", Vector3(228.5, 2.15, -10.36), Vector2(0.9, 1.2), PI)

func _poster(node_name: String, at: Vector3, size: Vector2, yaw := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.position = at
	mi.rotation.y = yaw
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = POSTER
	mat.albedo_color = Color(0.72, 0.64, 0.54)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi

func _paint_body(body: Node, tex: Texture2D) -> void:
	var mi: MeshInstance3D = null
	for ch in body.get_children():
		if ch is MeshInstance3D:
			mi = ch
			break
	if mi == null or tex == null:
		return
	var mat := Blocks.cel_textured(Color(0.55, 0.48, 0.42), tex, 3.0, 0.12)
	mat.set_shader_parameter("triplanar", 1.0)
	mat.set_shader_parameter("triplanar_scale", 0.18)
	mat.set_shader_parameter("fill_light", 0.22)
	mi.material_override = mat

func _cyl(node_name: String, at: Vector3, radius: float, length: float, rot: Vector3, color: Color) -> void:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.position = at
	mi.rotation = rot
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = length
	mi.mesh = cyl
	mi.material_override = Blocks.cel(color, 3.0, 0.04)
	add_child(mi)

func _dust(node_name: String, count: int, spread: Vector3, tint: Color, at := Vector3.ZERO) -> MultiMeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = Vector2(0.22, 0.22)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.albedo_texture = MOTE
	sm.albedo_color = tint
	sm.cull_mode = BaseMaterial3D.CULL_DISABLED
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	quad.material = sm
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = quad
	mm.instance_count = count
	var rng := RandomNumberGenerator.new()
	rng.seed = 808 + count
	for i in count:
		var p := Vector3(rng.randf_range(-spread.x, spread.x), rng.randf_range(-spread.y, spread.y), rng.randf_range(-spread.z, spread.z))
		var sc := rng.randf_range(0.55, 1.6)
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(sc, sc, sc)), p))
	var inst := MultiMeshInstance3D.new()
	inst.name = node_name
	inst.position = at
	inst.multimesh = mm
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return inst

static func _glow(color: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	return m

static func _haze(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = c
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

## Act I (1.1 / 1.1B / 1.3B, Nov 20 2026): the biggest cabinet under a dust sheet by the south wall (GRIND THE TERMS,
## Bailey lives in it; 1.1B pulls the sheet), and four ceiling fans (still until the power is on; act1.gd turns them).
func _act1() -> void:
	var cab := Blocks.solid(self, "BaileyCabinet", Vector3(226.5, 0.95, -12.2), Vector3(1.8, 1.9, 1.4), Color("2a2f5a"))
	for ch in cab.get_children():
		if ch is MeshInstance3D:
			(ch as MeshInstance3D).visible = false
	Kit.approved(self, "Bailey", "bailey_front.png", 1.9, Vector3(226.5, 0.0, -12.9), PI, "")
	var face := Sprite3D.new()
	face.name = "BaileyFace"
	face.texture = Kit.resident_tex("bailey_screen_face_apologetic.png")
	# Bezel close-up, centered on the CRT (0.45 m above the card's middle) and just in front of the cabinet.
	face.pixel_size = 0.44 / 368.0
	face.position = Vector3(226.5, 1.30, -12.94)
	face.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	face.shaded = false
	face.double_sided = true
	face.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	face.alpha_scissor_threshold = 0.4
	face.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	add_child(face)
	var play := Node3D.new()
	play.name = "BaileyPlay"
	play.set_script(preload("res://scripts/story/bailey_cabinet.gd"))
	play.position = Vector3(226.5, 1.25, -12.2)
	add_child(play)
	var scr := Blocks.visual(self, "BaileyScreen", Vector3(226.5, 1.7, -12.93), Vector3(1.3, 0.9, 0.03), Color("0d1020"))
	scr.visible = false
	scr.set_meta("bailey", true)
	var side := Label3D.new()
	side.name = "BaileySign"
	side.text = "GRIND THE TERMS"
	side.position = Vector3(226.5, 2.25, -13.05)
	side.rotation.y = PI
	side.modulate = Color("ffd24a")
	side.font_size = 40
	side.pixel_size = 0.008
	side.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	add_child(side)
	var sheet := Blocks.visual(self, "BaileySheet", Vector3(226.5, 1.05, -12.2), Vector3(2.0, 2.2, 1.6), SHEET)
	sheet.set_meta("sheet", true)
	_cloth_fold(sheet)
	for i in 4:
		var fan := Node3D.new()
		fan.name = "Fan%d" % i
		fan.position = Vector3(218.0 + i * 8.0, 5.6, -26.0)
		add_child(fan)
		Blocks.visual(fan, "BladeA", Vector3.ZERO, Vector3(2.4, 0.04, 0.3), Color("5a5048"))
		Blocks.visual(fan, "BladeB", Vector3.ZERO, Vector3(0.3, 0.04, 2.4), Color("5a5048"))
