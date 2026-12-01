extends Node3D
## A1 glass_row_edge (Act I milestone M3, Nov 19 2026). Ships in its own pack (build/web/districts/glass_row_edge.pck),
## never in index.pck. Holds the whole of MISSION P.2 Run, built in code from main-pack blocks like the yard, so the
## pack stays tiny. World coordinates (registry origin 0, 0, 0); ground y = 0 like the Yard and the edge apron.
##
## Route (west to east): the east fence gap (x 80, z 26 .. 32, opened by the story) -> the service alley behind
## Glass Row (x 82 .. 126, z 22 .. 36), where a parked delivery van blocks the middle lane and forces the shortcut
## choice: (A) over the dumpster, onto the loading dock, along its grindable ledge and down the stair set, or
## (B) up the parking ramp under the drone camera and down the far side -> the plaza (x 126 .. 178, z 0 .. 50) with
## the boutique, the Silver-tier mister kiosk and early shoppers -> the stair set at the east end with the loose drain
## grate beside it, on the left riding east (the culvert back under the Yard's NE corner is a story transition).
## Zero's face hops between three street screens (bus shelter, parking meter, store window): see p2_run.gd.

const Blocks = preload("res://scripts/world_blocks.gd")
const Pieces = preload("res://assets/library/skate_park/park_pieces.gd")
const Palette = preload("res://scripts/palette.gd")
const SHOP_A := preload("res://districts/glass_row_edge/art/shopper_a.png")
const SHOP_B := preload("res://districts/glass_row_edge/art/shopper_b.png")
const SHOP_C := preload("res://districts/glass_row_edge/art/shopper_c.png")
const ALLEY_WALL := preload("res://districts/glass_row_edge/art/alley_wall.png")
const GRIME := preload("res://districts/glass_row_edge/art/grime.png")
const KIOSK_ART := preload("res://districts/glass_row_edge/art/kiosk.png")
const ASPHALT := preload("res://districts/glass_row_edge/art/asphalt.png")
const WALK := preload("res://districts/glass_row_edge/art/sidewalk.png")
const SHUTTER := preload("res://districts/glass_row_edge/art/shutter.png")
const BRICK := preload("res://districts/glass_row_edge/art/brick.png")
const STUCCO := preload("res://districts/glass_row_edge/art/stucco.png")
const CONCRETE_TEX := preload("res://districts/glass_row_edge/art/concrete.png")
const METAL := preload("res://districts/glass_row_edge/art/metal.png")
const FASCIA := preload("res://districts/glass_row_edge/art/lumen_fascia.png")
const GRAFF := preload("res://districts/glass_row_edge/art/graffiti.png")
const SHOPPER_H := 1.76
const DOOR_H := 2.1
const WALK_Y := 0.14
const AD_BUS := preload("res://districts/glass_row_edge/art/screen_bus.png")
const AD_STORE := preload("res://districts/glass_row_edge/art/screen_store.png")
const AD_METER := preload("res://districts/glass_row_edge/art/screen_meter.png")
const VAN_SIDE := preload("res://districts/glass_row_edge/art/van_side.png")
const VAN_REAR := preload("res://districts/glass_row_edge/art/van_rear.png")
const VAN_CAB := preload("res://districts/glass_row_edge/art/van_cab.png")
const CRATE := preload("res://districts/glass_row_edge/art/crate_face.png")
const DUMPSTER_ART := preload("res://districts/glass_row_edge/art/dumpster.png")
const SKYLINE := preload("res://districts/glass_row_edge/art/skyline_dusk.png")

const CONCRETE := Color("8e9a97")
const ALLEY := Color("6f7472")
const GLASS := Color("9fd6e8")
const BACKS := Color("7c6f6a")
const LIME := Color("c6ff3d")
const SERA_BLUE := Color("9fe8ff")
const GRATE := Vector3(165.0, 0.0, 15.4)

func _ready() -> void:
	set_meta("district_id", "glass_row_edge")
	_alley()
	_dock()
	_garage()
	_plaza()
	_stairs_and_drain()
	_screens()
	_skyline()

func _alley() -> void:
	# the alley floor from the pack edge (x 82) to the plaza, flush with the apron (top y = 0)
	Blocks.solid(self, "AlleyFloor", Vector3(104.0, -0.5, 29.0), Vector3(44.0, 1.0, 14.0), ALLEY, Vector3.ZERO, 0.04)
	# the back walls of Glass Row (north) and the garage block (south)
	var wall_n := Blocks.solid(self, "AlleyWallNorth", Vector3(104.0, 4.0, 21.7), Vector3(44.0, 8.0, 0.6), BACKS)
	var wall_s := Blocks.solid(self, "AlleyWallSouth", Vector3(104.0, 4.0, 36.3), Vector3(44.0, 8.0, 0.6), BACKS)
	_paint(wall_n, BRICK, true)
	_paint(wall_s, BRICK, true)
	Blocks.visual(self, "AlleyCorniceN", Vector3(104.0, 7.85, 22.05), Vector3(44.0, 0.28, 0.36), Color("3a2824"))
	Blocks.visual(self, "AlleyCorniceS", Vector3(104.0, 7.85, 35.95), Vector3(44.0, 0.28, 0.36), Color("3a2824"))
	for i in 6:
		Blocks.visual(self, "AlleyStain%d" % i, Vector3(86.0 + i * 7.0, 0.02, 29.0 + (i % 2) * 1.4), Vector3(2.2, 0.02, 0.9), Color("5b605e"))
	Blocks.visual(self, "AlleyLane", Vector3(104.0, 0.03, 29.0), Vector3(40.0, 0.02, 0.12), Color("d8d2a8"))
	for i in 3:
		Blocks.visual(self, "AlleyDoor%d" % i, Vector3(90.0 + i * 12.0, 1.25, 22.06), Vector3(1.15, 2.3, 0.08), Color("4a342c"))
	for i in 4:
		var stain := _decal("AlleyGrime%d" % i, GRIME, Vector3(88.0 + i * 9.0, 2.2, 22.08), Vector2(1.8, 2.4))
		stain.rotation.y = PI
	_omni("AlleyLamp", Vector3(104.0, 5.6, 29.0), Color("ffb080"), 0.28, 16.0)
	_alley_dress()
	# the van in the middle lane: you cannot go straight through
	Blocks.solid(self, "DeliveryVan", Vector3(112.0, 1.3, 29.0), Vector3(9.0, 2.6, 4.6), Color("e8e4dc"))
	_wall_sign("VanLabel", "KEEP CLEAR", Vector3(112.0, 1.7, 31.55), Vector2(2.4, 0.28), 0.0, Color("2a241c"))
	_van_shape(get_node("DeliveryVan"))
	_wall_sign("AlleySign", "SERVICE ALLEY", Vector3(90.0, 5.4, 22.22), Vector2(2.2, 0.36), 0.0, Color("1c1a18"))
	# dumpster by the dock ramp ("over the dumpster")
	Blocks.solid(self, "Dumpster", Vector3(96.5, 0.7, 23.2), Vector3(2.6, 1.4, 1.6), Color("3f6a4a"))
	_dress_dumpster(get_node("Dumpster"))
	_alley_pipes()
	_alley_crates()
	_alley_lamps()

func _dock() -> void:
	# (A) loading dock along the north wall: ramp up 1.2 m, a deck with a grindable south edge, a stair set down east
	Pieces.wedge(self, "DockRamp", Vector3(100.0, 0.0, 24.4), 0.0, 3.0, 1.2, 4.0, 0.0)
	Blocks.solid(self, "DockDeck", Vector3(112.0, 0.6, 24.4), Vector3(18.0, 1.2, 4.0), Color("8a8580"))
	var ledge = load("res://scenes/grind_rail.tscn").instantiate()
	ledge.name = "DockLedge"
	ledge.kind = "ledge"
	ledge.length = 16.0
	ledge.position = Vector3(112.0, 1.2, 26.35)
	add_child(ledge)
	Blocks.add_slope(self, "DockStairs", Vector3(124.6, 0.0, 24.4), Vector3(121.0, 1.2, 24.4), 4.0, Color("9a948c"))
	for i in 4:
		Blocks.visual(self, "DockStep%d" % i, Vector3(121.45 + i * 0.9, 1.05 - i * 0.3, 24.4), Vector3(0.9, 0.06, 4.0), Color("b5aea4"))
	_wall_sign("DockSign", "LOADING", Vector3(110.0, 3.3, 22.22), Vector2(1.6, 0.32), 0.0, Color("2a2420"))

func _garage() -> void:
	# (B) parking ramp along the south wall: up 2.4 m over 6 m, a deck, down 6 m; a drone camera watches the deck
	Pieces.wedge(self, "GarageRampUp", Vector3(102.0, 0.0, 33.6), 0.0, 6.0, 2.4, 4.4, 0.0)
	Blocks.solid(self, "GarageDeck", Vector3(114.0, 1.2, 33.6), Vector3(12.0, 2.4, 4.4), Color("777c80"))
	Pieces.wedge(self, "GarageRampDown", Vector3(126.0, 0.0, 33.6), PI, 6.0, 2.4, 4.4, 0.0)
	Blocks.solid(self, "GarageRoof", Vector3(114.0, 5.6, 33.6), Vector3(12.0, 0.4, 5.0), Color("5e6266"))
	var cam := Node3D.new()
	cam.name = "DroneCamera"
	cam.position = Vector3(114.0, 5.0, 35.6)
	cam.add_to_group("spray_target")
	cam.add_to_group("painted_camera")
	cam.set_meta("camera_id", "parking")
	cam.set_meta("camera_lens_color", Color("ff3b1f"))
	add_child(cam)
	Blocks.visual(cam, "Body", Vector3.ZERO, Vector3(0.5, 0.35, 0.7), Color("2b2d30"))
	Blocks.visual(cam, "Lens", Vector3(0, -0.05, -0.38), Vector3(0.18, 0.18, 0.06), Color("ff3b1f"))
	_wall_sign("GarageSign", "NO PARKING", Vector3(108.0, 3.6, 35.95), Vector2(1.5, 0.32), PI, Color("1a1c22"))
	_wall_sign("CameraSign", "CAMERA IN USE", Vector3(116.4, 4.35, 35.95), Vector2(1.7, 0.28), PI, Color("1a1c22"))

func _plaza() -> void:
	var floor := Blocks.solid(self, "PlazaFloor", Vector3(152.0, -0.5, 25.0), Vector3(52.0, 1.0, 50.0), Color("2a2c30"), Vector3.ZERO, 0.04)
	_paint(floor, ASPHALT, true)
	_street()
	# Collision only. The cream box is hidden; the row in front of it is the street.
	var shop := Blocks.solid(self, "Boutique", Vector3(146.0, 4.5, 1.0), Vector3(22.0, 9.0, 2.0), Color("f2eee6"))
	for ch in shop.get_children():
		if ch is MeshInstance3D:
			(ch as MeshInstance3D).visible = false
	_block()
	_storefront()
	Blocks.visual(self, "BoutiqueGlass", Vector3(146.0, 2.0, 1.2), Vector3(0.02, 0.02, 0.02), GLASS)
	var b := Blocks.label(self, "LUMEN & LINEN · COMFORT TIERS INSIDE", Vector3(146.0, 7.6, 2.4), Color("3a3a44"), 28)
	b.name = "BoutiqueSign"
	b.visible = false
	# the mister kiosk: a post, a fan head, a mist cone that switches off as he passes
	var kiosk := Node3D.new()
	kiosk.name = "MisterKiosk"
	kiosk.position = Vector3(150.0, WALK_Y, 5.2)
	add_child(kiosk)
	Blocks.visual(kiosk, "Base", Vector3(0, 0.18, 0), Vector3(1.05, 0.36, 1.05), Color("c5ccd0"))
	Blocks.solid(kiosk, "Post", Vector3(0, 1.15, 0), Vector3(0.28, 1.7, 0.28), Color("d9dde0"))
	Blocks.visual(kiosk, "Head", Vector3(0, 2.35, 0.15), Vector3(0.9, 0.42, 0.55), Color("b8c0c6"))
	Blocks.visual(kiosk, "Nozzle", Vector3(0, 2.05, 0.48), Vector3(0.72, 0.08, 0.1), SERA_BLUE)
	for part in ["Base", "Head", "Nozzle"]:
		var piece := kiosk.get_node(part)
		if piece is MeshInstance3D:
			piece.visible = false
	for ch in kiosk.get_node("Post").get_children():
		if ch is MeshInstance3D:
			(ch as MeshInstance3D).visible = false
	_cutout(kiosk, "Art", KIOSK_ART, 2.15, Vector3(0, 0, 0.15))
	_omni("KioskGlow", Vector3(150.0, 2.4, 7.2), Color("9fe8ff"), 0.9, 7.0)
	var mist := MeshInstance3D.new()
	mist.name = "Mist"
	var cone := CylinderMesh.new()
	cone.top_radius = 0.2
	cone.bottom_radius = 1.4
	cone.height = 2.2
	mist.mesh = cone
	var mm := StandardMaterial3D.new()
	mm.albedo_color = Color(0.85, 0.95, 1.0, 0.35)
	mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mist.material_override = mm
	mist.position = Vector3(0, 1.2, 1.0)
	kiosk.add_child(mist)
	var tag := Label3D.new()
	tag.name = "KioskTag"
	tag.text = "COMFORT MIST · SILVER TIER"
	tag.font_size = 22
	tag.modulate = SERA_BLUE
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.position = Vector3(0, 3.0, 0)
	kiosk.add_child(tag)
	# Unnamed extras on the sidewalk. Painted stand-ins, marked PLACEHOLDER. No names and no lines.
	var spots := [
		Vector3(138.85, WALK_Y, 4.25),
		Vector3(143.4, WALK_Y, 4.55),
		Vector3(147.2, WALK_Y, 4.15),
		Vector3(154.6, WALK_Y, 4.7),
		Vector3(141.1, WALK_Y, 5.15),
	]
	var sheets: Array[Texture2D] = [SHOP_A, SHOP_B, SHOP_C, SHOP_A, SHOP_B]
	for i in spots.size():
		_shopper("Shopper%d" % i, spots[i], sheets[i])
	# planters and a low wall line the plaza
	for p in [Vector3(134, 0.45, 18), Vector3(134, 0.45, 32), Vector3(158, 0.45, 40)]:
		Blocks.solid(self, "Planter%d" % int(p.z), p, Vector3(3.0, 0.9, 1.6), Color("6d6359"))
	Blocks.solid(self, "PlazaWallSouth", Vector3(152.0, 0.6, 50.3), Vector3(52.0, 1.2, 0.6), Palette.PARK_WALL)
	Blocks.solid(self, "PlazaWallEast", Vector3(178.3, 2.0, 25.0), Vector3(0.6, 4.0, 50.0), BACKS)
	# The curb already stops the plaza. A taller face makes that edge read as the end of the street.
	Blocks.visual(self, "PlazaEdge", Vector3(178.55, 6.0, 25.0), Vector3(0.35, 8.0, 50.0), BACKS.darkened(0.12))
	# side walls of the plaza mouth so the alley reads as an alley
	Blocks.solid(self, "PlazaMouthNorth", Vector3(127.0, 4.0, 11.0), Vector3(2.0, 8.0, 21.4), BACKS)
	Blocks.solid(self, "PlazaMouthSouth", Vector3(127.0, 4.0, 43.3), Vector3(2.0, 8.0, 14.0), BACKS)
	var pl := Blocks.label(self, "GLASS ROW PLAZA", Vector3(150.0, 6.4, 24.0), Palette.LABEL, 40)
	pl.name = "PlazaSign"

func _stairs_and_drain() -> void:
	# a stair set up to the boutique terrace at the east end (2 m), and the loose storm-drain grate tucked under its
	# south (left, riding east) stringer
	Blocks.add_slope(self, "TerraceStairs", Vector3(162.0, 0.0, 22.0), Vector3(170.0, 2.0, 22.0), 6.0, Color("a8a29a"))
	for i in 8:
		Blocks.visual(self, "TerraceStep%d" % i, Vector3(162.5 + i, 0.25 + i * 0.25, 22.0), Vector3(1.0, 0.06, 6.0), Color("c2bbb0"))
	Blocks.solid(self, "Terrace", Vector3(174.0, 1.0, 22.0), Vector3(8.0, 2.0, 12.0), Color("b9b2a7"))
	var grate := Node3D.new()
	grate.name = "DrainGrate"
	grate.position = GRATE
	add_child(grate)
	Blocks.visual(grate, "Frame", Vector3(0, 0.02, 0), Vector3(1.6, 0.03, 1.2), Color("2b2a28"))
	for i in 5:
		Blocks.visual(grate, "Bar%d" % i, Vector3(-0.6 + i * 0.3, 0.04, 0), Vector3(0.08, 0.03, 1.1), Color("5a5650"))
	# The drop is still a fade (P2_CULVERT_IS_FADE). The mouth only shows where he goes.
	Blocks.visual(grate, "Mouth", Vector3(0, 0.012, 0), Vector3(1.3, 0.02, 0.95), Color("0c0b0a"))
	var lbl := Label3D.new()
	lbl.name = "GrateTag"
	lbl.text = "STORM DRAIN"
	lbl.font_size = 20
	lbl.modulate = Color("d8d0c8")
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.position = Vector3(0, 1.2, 0)
	grate.add_child(lbl)

func _screens() -> void:
	# the three street screens Zero borrows (the face shows only while he talks)
	_screen("ScreenMeter", Vector3(96.0, 1.25, 35.7), Vector3(0.0, PI, 0.0), Vector2(0.5, 0.4), "PARKING  0:00", AD_METER)
	_screen("ScreenBusShelter", Vector3(138.0, 1.6, 30.0), Vector3(0.0, -PI * 0.5, 0.0), Vector2(1.6, 2.2), "SILVER TIER\nSTAY COMFORTABLE", AD_BUS)
	_screen("ScreenStore", Vector3(162.0, 2.0, 9.0), Vector3.ZERO, Vector2(2.2, 1.3), "NEW: COOLING\nWEAR", AD_STORE)
	Blocks.solid(self, "BusShelterRoof", Vector3(138.6, 2.9, 30.0), Vector3(1.8, 0.15, 4.0), Color("9aa3a8"))
	Blocks.visual(self, "BusPostW", Vector3(138.6, 1.4, 28.2), Vector3(0.1, 2.7, 0.1), Color("6a7278"))
	Blocks.visual(self, "BusPostE", Vector3(138.6, 1.4, 31.8), Vector3(0.1, 2.7, 0.1), Color("6a7278"))

func _screen(node_name: String, pos: Vector3, rot: Vector3, size: Vector2, idle: String, ad_tex: Texture2D) -> void:
	var s := Node3D.new()
	s.name = node_name
	s.position = pos
	s.rotation = rot
	add_child(s)
	Blocks.visual(s, "Frame", Vector3(0, 0, -0.05), Vector3(size.x + 0.12, size.y + 0.12, 0.08), Color("222326"))
	Blocks.visual(s, "Glass", Vector3(0, 0, 0.0), Vector3(size.x, size.y, 0.02), Color("1a2a33"))
	var ad := Label3D.new()
	ad.name = "Ad"
	ad.text = idle
	ad.font_size = 18
	ad.modulate = Color(1, 1, 1, 0)
	ad.position = Vector3(0, 0, 0.03)
	s.add_child(ad)
	if ad_tex != null:
		var art := Sprite3D.new()
		art.name = "AdArt"
		art.texture = ad_tex
		art.pixel_size = size.y / float(ad_tex.get_height())
		art.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		art.shaded = false
		art.double_sided = true
		art.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		ad.add_child(art)
	var face := Label3D.new()
	face.name = "Face"
	face.text = ""
	face.visible = false
	face.position = Vector3(0, 0, 0.04)
	s.add_child(face)
	var card := Sprite3D.new()
	card.name = "ZeroFace"
	# The shipped deadpan. load() so this district pack does not have to swallow the file if the path is built at runtime.
	var face_tex := load("res://assets/zero_puppet/" + "zero_face_deadpan.png") as Texture2D
	card.texture = face_tex
	var face_px := 256.0
	if face_tex != null:
		face_px = float(face_tex.get_height())
	card.pixel_size = minf(size.x, size.y) * 0.72 / face_px
	card.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	card.shaded = false
	card.double_sided = true
	card.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	card.alpha_scissor_threshold = 0.4
	card.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	face.add_child(card)

func _skyline() -> void:
	# Mid-ground volumes, each its own building, between the block and the painted skyline.
	# They get lighter and cooler with distance. No single black cap.
	_mid("MidA", Vector3(132.0, 8.0, -8.0), Vector3(8.0, 16.0, 5.0), BRICK, Color("8a5a48"))
	_mid("MidB", Vector3(146.0, 10.0, -11.0), Vector3(10.0, 20.0, 5.0), CONCRETE_TEX, Color("9aa3ae"))
	_mid("MidC", Vector3(160.0, 7.0, -7.5), Vector3(7.0, 14.0, 4.5), STUCCO, Color("d5cfc4"))
	_mid("MidD", Vector3(172.0, 9.0, -12.5), Vector3(8.0, 18.0, 5.0), CONCRETE_TEX, Color("b7c0cc"))
	_haze("HazeNear", Vector3(150.0, 12.0, -15.0), Vector2(80.0, 22.0), Color(0.78, 0.7, 0.78, 0.22))
	# The card starts low enough that the mid buildings cover its feet and the towers rise between them.
	_backdrop("SkylinePlaza", Vector3(150.0, 16.0, -20.0), Vector2(96.0, 20.0), SKYLINE, 0.0)
	_haze("HazeFar", Vector3(150.0, 18.0, -18.5), Vector2(90.0, 16.0), Color(0.85, 0.75, 0.8, 0.16))
	_mid("AlleyEnd", Vector3(74.0, 5.0, 29.0), Vector3(6.0, 10.0, 14.0), BRICK, Color("6a4038"))
	_backdrop("SkyAlley", Vector3(71.5, 15.5, 29.0), Vector2(34.0, 13.0), SKYLINE, -PI * 0.5)

## Asphalt, a raised sidewalk, a curb, a worn crosswalk. Visual only, so the skate line stays on the floor slab.
func _street() -> void:
	var walk := Blocks.visual(self, "Sidewalk", Vector3(146.0, WALK_Y * 0.5, 4.15), Vector3(28.0, WALK_Y, 4.1), Color("d5d0c6"))
	walk.material_override = Blocks.cel_textured(Color("e4e0d6"), WALK, 3.0, 0.04)
	var walk_mat := walk.material_override as ShaderMaterial
	walk_mat.set_shader_parameter("triplanar", 1.0)
	walk_mat.set_shader_parameter("triplanar_scale", 0.55)
	Blocks.visual(self, "Curb", Vector3(146.0, 0.08, 6.28), Vector3(28.0, 0.16, 0.32), Color("111114"))
	for i in 7:
		var stripe := Blocks.visual(self, "Crosswalk%d" % i, Vector3(142.2 + i * 0.85, 0.025, 9.2), Vector3(0.42, 0.02, 3.4), Color("e8e4da"))
		stripe.material_override = _flat(Color("f4f1ea"), 0.0)
	for i in 5:
		var g := _decal("StreetGrime%d" % i, GRIME, Vector3(136.0 + i * 5.5, 0.04, 11.0 + (i % 2) * 1.6), Vector2(1.6, 0.9))
		g.rotation.x = -PI * 0.5
	_car("ParkedA", Vector3(132.4, 0.0, 8.6), 0.12, Color("3a3e44"), "sedan")
	_car("ParkedB", Vector3(158.5, 0.0, 8.8), -0.06, Color("6a6248"), "hatch")
	_car("ParkedD", Vector3(170.5, 0.0, 9.4), 0.04, Color("4a4038"), "van")
	_streetlight("LampA", Vector3(134.0, 0.0, 6.55))
	_streetlight("LampB", Vector3(148.0, 0.0, 6.55))
	_streetlight("LampC", Vector3(162.0, 0.0, 6.55))
	_streetlight("LampD", Vector3(174.0, 0.0, 14.6))
	_furniture()
	Blocks.visual(self, "TrashCan", Vector3(139.6, 0.38, 6.05), Vector3(0.42, 0.62, 0.42), Color("1a1a1c"))
	Blocks.visual(self, "TrashBag", Vector3(140.15, 0.22, 6.15), Vector3(0.38, 0.28, 0.32), Color("111111"))
	var bag := get_node("TrashBag") as MeshInstance3D
	bag.material_override = _flat(Color("e10600"), 0.0)

## The north block: six buildings, each its own height and skin, stepped in depth so the street is not one wall.
func _block() -> void:
	# center x, south face z, width, height, depth, texture, tint, floors, columns
	_bldg("BldgBrick", 131.2, 3.15, 6.4, 12.0, 3.2, BRICK, Color("a86850"), 4, 2)
	_bldg("BldgLumen", 142.6, 2.55, 13.2, 8.4, 2.6, STUCCO, Color("f3efe4"), 2, 4)
	_bldg("BldgConcrete", 153.6, 3.35, 7.6, 15.5, 3.4, CONCRETE_TEX, Color("b7b3ab"), 6, 3)
	_bldg("BldgMetal", 160.8, 2.35, 5.4, 6.6, 2.4, METAL, Color("6a6e72"), 1, 2)
	_bldg("BldgGraff", 167.4, 2.9, 6.2, 10.5, 3.0, BRICK, Color("7a5348"), 3, 2)
	# The other side of the street, so a look down the block has a canyon.
	# East of the hero view, so they read when you look down the block and stay out of the plaza camera.
	# Full south wall of the canyon. Visual only, north face toward the street, clear of the grate.
	_bldg("South0", 132.0, 16.2, 7.2, 9.5, 3.0, BRICK, Color("8a5848"), 3, 2, true)
	_bldg("South1", 141.5, 16.5, 8.0, 13.0, 3.2, CONCRETE_TEX, Color("a8a49c"), 5, 3, true)
	_bldg("South2", 151.0, 16.1, 7.4, 8.2, 2.8, STUCCO, Color("e6e0d4"), 2, 2, true)
	_bldg("South3", 160.5, 16.6, 8.2, 15.0, 3.2, BRICK, Color("6e463c"), 5, 3, true)
	_bldg("South4", 170.0, 16.3, 6.6, 11.0, 3.0, METAL, Color("5c6064"), 3, 2, true)
	# Closes the east end of the view so it ends in a building.
	_bldg("BlockEnd", 184.0, 12.0, 10.0, 18.0, 4.0, CONCRETE_TEX, Color("8e96a0"), 6, 3, false)
	_escape("BldgBrick")
	_ac("BldgConcrete")
	_downspout("SpoutBrick", Vector3(134.2, 6.0, 3.2))
	_downspout("SpoutLumen", Vector3(149.0, 4.2, 2.6))
	_downspout("SpoutConcrete", Vector3(157.2, 7.6, 3.4))
	_bill(self, "GraffPatch", Vector3(167.6, 2.4, 3.05), Vector2(2.4, 1.35), GRAFF, 0.0, false)
	for i in 4:
		var stain := _decal("FacadeGrime%d" % i, GRIME, Vector3(132.0 + i * 9.0, 1.3, 3.2), Vector2(1.4, 1.6))
		stain.rotation.y = 0.0

## Ground floor of Lumen & Linen. Door 2.1 m. The fascia image is the sign.
func _storefront() -> void:
	var door_y := WALK_Y + DOOR_H * 0.5
	var door := Blocks.visual(self, "ShopDoor", Vector3(137.05, door_y, 2.72), Vector3(1.02, DOOR_H, 0.08), Color("1a120e"))
	door.material_override = _flat(Color("140e0c"), 0.0)
	Blocks.visual(self, "DoorFrame", Vector3(137.05, door_y, 2.64), Vector3(1.22, DOOR_H + 0.12, 0.06), Color("1a1a1c"))
	Blocks.visual(self, "DoorGlass", Vector3(137.05, WALK_Y + 1.55, 2.77), Vector3(0.42, 0.7, 0.02), Color("9fd6e8"))
	Blocks.visual(self, "DoorPull", Vector3(137.45, WALK_Y + 1.05, 2.78), Vector3(0.04, 0.7, 0.04), Color("c8c4bc"))
	for i in 3:
		var x := 140.6 + i * 2.6
		_shop_window("Bay%d" % i, Vector3(x, WALK_Y + 1.45, 2.62))
	var sign := Node3D.new()
	sign.name = "LumenSign"
	sign.position = Vector3(143.4, WALK_Y + 3.05, 2.78)
	add_child(sign)
	var plate := _bill(sign, "BoutiqueFacade", Vector3.ZERO, Vector2(8.6, 1.55), FASCIA, 0.0, false)
	var lit := plate.material_override as StandardMaterial3D
	lit.emission_enabled = true
	lit.emission = Color("fff4e0")
	lit.emission_energy_multiplier = 0.45
	Blocks.visual(self, "BoutiqueAwning", Vector3(143.4, WALK_Y + 3.95, 3.15), Vector3(8.8, 0.08, 1.2), Color("e10600"))
	_omni("StoreGlow", Vector3(143.4, WALK_Y + 3.3, 4.6), Color("fff6e0"), 0.55, 6.5)
	_bill(self, "ShutterBay", Vector3(160.8, WALK_Y + 1.45, 2.5), Vector2(3.4, 2.6), SHUTTER, 0.0, false)
	var mark := Blocks.label(self, "PLACEHOLDER", Vector3(160.8, WALK_Y + 3.05, 2.62), Color("e2ff3d"), 16)
	mark.name = "ShutterStamp"
	mark.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	_car("ParkedC", Vector3(136.8, 0.0, 11.0), 0.35, Color("2c3034"), "sedan")

func _shop_window(node_name: String, at: Vector3) -> void:
	var glass := Blocks.visual(self, node_name, at, Vector3(1.7, 1.45, 0.04), Color("241c16"))
	glass.material_override = _flat(Color("ffd2a4"), 0.55)
	Blocks.visual(self, node_name + "Curtain", at + Vector3(-0.45, 0.05, 0.03), Vector3(0.45, 1.2, 0.02), Color("efe8dc"))
	Blocks.visual(self, node_name + "Top", at + Vector3(0, 0.78, 0.05), Vector3(1.9, 0.08, 0.08), Color("111114"))
	Blocks.visual(self, node_name + "Bot", at + Vector3(0, -0.78, 0.05), Vector3(1.9, 0.08, 0.08), Color("111114"))
	Blocks.visual(self, node_name + "Sill", at + Vector3(0, -0.86, 0.16), Vector3(2.0, 0.07, 0.22), Color("e8e2d4"))

func _bldg(node_name: String, x: float, face_z: float, width: float, height: float, depth: float, tex: Texture2D, tint: Color, floors: int, cols: int, flip := false) -> Node3D:
	var dir := -1.0 if flip else 1.0
	var n := Node3D.new()
	n.name = node_name
	n.position = Vector3(x, height * 0.5, face_z - dir * depth * 0.5)
	add_child(n)
	var wall := Blocks.visual(n, "Mass", Vector3.ZERO, Vector3(width, height, depth), tint)
	var mat := Blocks.cel_textured(tint, tex, 3.0, 0.05)
	mat.set_shader_parameter("triplanar", 1.0)
	mat.set_shader_parameter("triplanar_scale", 0.62)
	wall.material_override = mat
	var front := dir * depth * 0.5
	Blocks.visual(n, "Cornice", Vector3(0, height * 0.5, front + dir * 0.12), Vector3(width + 0.25, 0.28, 0.36), tint.lightened(0.12))
	for f in floors:
		for c in cols:
			var wx := -width * 0.5 + (float(c) + 0.5) * width / float(cols)
			var wy := -height * 0.5 + 3.6 + float(f) * 2.15
			if wy > height * 0.5 - 0.9:
				continue
			_recess(n, "Win%d_%d" % [f, c], Vector3(wx, wy, front), (f + c) % 3 != 0, dir)
	if node_name != "BldgLumen" and node_name != "BlockEnd":
		_ground_bay(n, width, height, front, dir, node_name)
	_roof_bits(n, width, height, front, dir, node_name)
	return n

func _recess(parent: Node, node_name: String, at: Vector3, lit: bool, out_dir := 1.0) -> void:
	var o := Vector3(0, 0, out_dir)
	var glass := Blocks.visual(parent, node_name, at + o * 0.07, Vector3(0.72, 1.15, 0.02), Color("1c1814"))
	if lit:
		var room := Blocks.visual(parent, node_name + "Room", at + o * 0.015, Vector3(0.64, 1.02, 0.02), Color("3a2418"))
		room.material_override = _flat(Color("ffb060"), 0.65)
		Blocks.visual(parent, node_name + "Shade", at + o * 0.03 + Vector3(0.14, -0.12, 0), Vector3(0.22, 0.4, 0.02), Color("1a120e"))
		var gm := StandardMaterial3D.new()
		gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		gm.albedo_color = Color(0.75, 0.88, 0.95, 0.28)
		gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		gm.cull_mode = BaseMaterial3D.CULL_DISABLED
		glass.material_override = gm
		Blocks.visual(parent, node_name + "Curtain", at + o * 0.05 + Vector3(-0.18, 0.08, 0), Vector3(0.18, 0.9, 0.02), Color("f4efe6"))
	else:
		glass.material_override = _flat(Color("141210"), 0.0)
	Blocks.visual(parent, node_name + "L", at + o * 0.09 + Vector3(-0.4, 0, 0), Vector3(0.07, 1.28, 0.06), Color("1a1a1c"))
	Blocks.visual(parent, node_name + "R", at + o * 0.09 + Vector3(0.4, 0, 0), Vector3(0.07, 1.28, 0.06), Color("1a1a1c"))
	Blocks.visual(parent, node_name + "T", at + o * 0.09 + Vector3(0, 0.62, 0), Vector3(0.88, 0.07, 0.06), Color("1a1a1c"))
	Blocks.visual(parent, node_name + "Sill", at + o * 0.14 + Vector3(0, -0.66, 0), Vector3(0.98, 0.06, 0.2), Color("d8d2c6"))

func _ground_bay(parent: Node3D, width: float, height: float, front: float, dir: float, id: String) -> void:
	var o := Vector3(0, 0, dir)
	var y := -height * 0.5 + 1.25
	var bay := minf(width - 0.8, 3.6)
	var at := Vector3(0, y, front)
	var shutter := id == "BldgMetal" or id == "South4" or id == "South2"
	if shutter:
		var sheet := Blocks.visual(parent, "Shutter", at + o * 0.1, Vector3(bay * 0.72, 2.2, 0.06), Color("3a3e42"))
		sheet.material_override = _flat(Color("2e3236"), 0.05)
		for i in 6:
			Blocks.visual(parent, "ShutterRib%d" % i, at + o * 0.14 + Vector3(-bay * 0.12, -0.9 + i * 0.32, 0), Vector3(bay * 0.7, 0.04, 0.02), Color("1a1c1e"))
		Blocks.visual(parent, "DoorHole", at + o * 0.08 + Vector3(bay * 0.38, -0.1, 0), Vector3(0.72, 2.0, 0.1), Color("141210"))
		Blocks.visual(parent, "Door", at + o * 0.12 + Vector3(bay * 0.38, -0.1, 0), Vector3(0.62, 1.9, 0.05), Color("3a241c"))
		return
	var room := Blocks.visual(parent, "ShopRoom", at + o * 0.02, Vector3(bay - 0.2, 1.7, 0.04), Color("3a2820"))
	room.material_override = _flat(Color("ffc090"), 0.5)
	for i in 3:
		Blocks.visual(parent, "Shelf%d" % i, at + o * 0.04 + Vector3(-bay * 0.22 + i * bay * 0.22, -0.15, 0), Vector3(0.35, 0.55, 0.2), Color("c4b8a4"))
	var glass := Blocks.visual(parent, "ShopGlass", at + o * 0.08, Vector3(bay - 0.15, 1.65, 0.02), Color("9ec4d4"))
	var gm := StandardMaterial3D.new()
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.albedo_color = Color(0.75, 0.86, 0.92, 0.22)
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.material_override = gm
	Blocks.visual(parent, "Kick", at + o * 0.1 + Vector3(-bay * 0.12, -0.95, 0), Vector3(bay * 0.72, 0.28, 0.06), Color("1a1a1c"))
	Blocks.visual(parent, "HeadFrame", at + o * 0.1 + Vector3(-bay * 0.12, 0.9, 0), Vector3(bay * 0.72, 0.08, 0.06), Color("1a1a1c"))
	Blocks.visual(parent, "DoorHole", at + o * 0.05 + Vector3(bay * 0.36, -0.12, 0), Vector3(0.78, 2.05, 0.16), Color("120e0c"))
	Blocks.visual(parent, "Door", at + o * 0.12 + Vector3(bay * 0.36, -0.12, 0), Vector3(0.64, 1.9, 0.05), Color("4a3428"))
	if id != "BldgBrick":
		Blocks.visual(parent, "Awning", at + o * 0.55 + Vector3(0, 1.15, 0), Vector3(bay + 0.2, 0.06, 0.9), Color("e10600") if id.hash() % 2 == 0 else Color("1a1a1c"))

func _roof_bits(parent: Node3D, width: float, height: float, _front: float, _dir: float, id: String) -> void:
	var lift := 0.0
	if id == "BldgMetal" or id == "South4":
		lift = 0.7
		Blocks.visual(parent, "Shed", Vector3(0, height * 0.5 + 0.55, 0), Vector3(width * 0.72, 0.14, 1.6), Color("3a3e42"))
	elif id == "BldgStucco" or id == "South2":
		lift = 0.28
	elif id == "BlockEnd":
		lift = 0.9
		Blocks.visual(parent, "Bulkhead", Vector3(0, height * 0.5 + 0.7, 0), Vector3(width * 0.4, 1.1, 1.2), Color("2e3236"))
	Blocks.visual(parent, "Parapet", Vector3(0, height * 0.5 + 0.18 + lift * 0.15, 0), Vector3(width, 0.36 + lift * 0.2, 0.2), Color("2a2a2c"))
	Blocks.visual(parent, "Vent", Vector3(width * 0.2, height * 0.5 + 0.4 + lift * 0.2, 0), Vector3(0.45, 0.35, 0.45), Color("3a3a3c"))
	if id == "BldgConcrete" or id == "South3" or id == "South1":
		var tank := MeshInstance3D.new()
		tank.name = "Tank"
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.45
		cyl.bottom_radius = 0.45
		cyl.height = 0.7
		tank.mesh = cyl
		tank.position = Vector3(-width * 0.22, height * 0.5 + 0.55, 0)
		tank.material_override = Blocks.cel(Color("8a9094"), 3.0, 0.04)
		parent.add_child(tank)

func _wall_sign(node_name: String, text: String, at: Vector3, size: Vector2, yaw: float, plate: Color) -> Node3D:
	var n := Node3D.new()
	n.name = node_name
	n.position = at
	n.rotation.y = yaw
	add_child(n)
	var board := Blocks.visual(n, "Plate", Vector3(0, 0, 0.02), Vector3(size.x, size.y, 0.05), plate)
	board.material_override = _flat(plate, 0.12)
	var line := Label3D.new()
	line.name = "Letters"
	line.text = text
	line.font_size = 42
	line.pixel_size = size.y * 0.42 / 42.0
	line.modulate = Color("f4efe4")
	line.outline_size = 0
	line.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	line.position = Vector3(0, 0, 0.06)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.add_child(line)
	return n

func _mid(node_name: String, at: Vector3, size: Vector3, tex: Texture2D, tint: Color) -> void:
	var n := Node3D.new()
	n.name = node_name
	n.position = at
	add_child(n)
	var wall := Blocks.visual(n, "Mass", Vector3.ZERO, size, tint)
	var mat := Blocks.cel_textured(tint, tex, 3.0, 0.04)
	mat.set_shader_parameter("triplanar", 1.0)
	mat.set_shader_parameter("triplanar_scale", 0.4)
	wall.material_override = mat
	var cols := 3
	var rows := maxi(2, int(size.y / 3.2))
	for r in rows:
		for c in cols:
			var x := -size.x * 0.5 + (float(c) + 0.5) * size.x / float(cols)
			var y := -size.y * 0.5 + 2.2 + float(r) * 2.6
			if y > size.y * 0.5 - 0.8:
				continue
			var pane := Blocks.visual(n, "P%d_%d" % [r, c], Vector3(x, y, size.z * 0.5 + 0.02), Vector3(0.55, 0.9, 0.04), Color("1a2228"))
			pane.material_override = _flat(Color("c9d4de"), 0.12)

func _haze(node_name: String, at: Vector3, size: Vector2, color: Color) -> void:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.position = at
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = color
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

func _escape(building: String) -> void:
	var host := get_node_or_null(building) as Node3D
	if host == null:
		return
	for i in 4:
		var y := -4.2 + float(i) * 2.1
		Blocks.visual(host, "Landing%d" % i, Vector3(2.4, y, 1.85), Vector3(1.3, 0.06, 0.7), Color("2a2a2c"))
		Blocks.visual(host, "Rail%d" % i, Vector3(2.4, y + 0.45, 2.15), Vector3(1.3, 0.04, 0.04), Color("1a1a1c"))
	Blocks.visual(host, "Ladder", Vector3(3.0, 0.2, 2.05), Vector3(0.08, 8.0, 0.08), Color("1a1a1c"))

func _ac(building: String) -> void:
	var host := get_node_or_null(building) as Node3D
	if host == null:
		return
	for i in 3:
		Blocks.visual(host, "AC%d" % i, Vector3(-2.2 + float(i) * 1.8, 1.2, 1.9), Vector3(0.7, 0.42, 0.4), Color("c8c4b8"))

func _downspout(node_name: String, at: Vector3) -> void:
	_cyl(node_name, at, 0.05, at.y * 2.0, Vector3.ZERO, Color("5c6166"))

func _sign_line(parent: Node, node_name: String, text: String, y: float, px: float) -> void:
	var line := Label3D.new()
	line.name = node_name
	line.text = text
	line.font_size = 48
	line.pixel_size = px
	line.modulate = Color("111114")
	line.outline_size = 0
	line.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	line.position = Vector3(0, y, 0.08)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(line)

func _rise(node_name: String, at: Vector3, size: Vector3, color: Color) -> void:
	Blocks.visual(self, node_name, at, size, color)

func _windows_on(origin: Vector3, width: float, top: float, cols: int, rows: int) -> void:
	for r in rows:
		for c in cols:
			var x := origin.x - width * 0.5 + (c + 0.5) * width / float(cols)
			var y := 1.6 + r * (top / float(rows))
			Blocks.visual(self, "Punch%d_%d_%d" % [int(origin.x), r, c], Vector3(x, y, origin.z), Vector3(0.7, 1.1, 0.08), Color("0e1216"))

func _car(node_name: String, at: Vector3, yaw: float, color: Color, kind := "sedan") -> void:
	var n := Node3D.new()
	n.name = node_name
	n.position = at
	n.rotation.y = yaw
	add_child(n)
	var length := 4.45
	var cabin_x := -0.15
	var cabin_len := 2.05
	var cabin_h := 0.46
	if kind == "hatch":
		length = 3.85
		cabin_x = -0.05
		cabin_len = 2.15
		cabin_h = 0.5
	elif kind == "van":
		length = 4.15
		cabin_x = 0.15
		cabin_len = 2.6
		cabin_h = 0.85
	var half := length * 0.5
	Blocks.visual(n, "Rocker", Vector3(0, 0.22, 0), Vector3(length - 0.15, 0.16, 1.62), color.darkened(0.22))
	Blocks.visual(n, "Body", Vector3(0.05, 0.48, 0), Vector3(length - 0.35, 0.38, 1.58), color)
	Blocks.visual(n, "Hood", Vector3(half - 0.7, 0.58, 0), Vector3(1.05, 0.16, 1.48), color.lightened(0.04))
	if kind != "hatch" and kind != "van":
		Blocks.visual(n, "Trunk", Vector3(-half + 0.55, 0.58, 0), Vector3(0.85, 0.22, 1.48), color.darkened(0.04))
	var cabin_y := 0.78 + cabin_h * 0.35
	if kind == "van":
		cabin_y = 1.05
	Blocks.visual(n, "Cabin", Vector3(cabin_x, cabin_y, 0), Vector3(cabin_len, cabin_h, 1.42), color.lightened(0.06))
	var glass := Blocks.visual(n, "Glass", Vector3(cabin_x, cabin_y + 0.04, 0), Vector3(cabin_len - 0.25, cabin_h * 0.62, 1.32), Color("1a2830"))
	glass.material_override = _flat(Color("8eb4c4"), 0.18)
	Blocks.visual(n, "Seam", Vector3(cabin_x + 0.15, 0.5, 0.8), Vector3(0.02, 0.42, 0.02), color.darkened(0.35))
	Blocks.visual(n, "Seam2", Vector3(cabin_x + 0.15, 0.5, -0.8), Vector3(0.02, 0.42, 0.02), color.darkened(0.35))
	Blocks.visual(n, "BumperF", Vector3(half - 0.06, 0.28, 0), Vector3(0.1, 0.16, 1.5), Color("c8c4bc"))
	Blocks.visual(n, "BumperR", Vector3(-half + 0.06, 0.28, 0), Vector3(0.08, 0.14, 1.45), Color("2a2a2c"))
	var head_l := Blocks.visual(n, "HeadL", Vector3(half - 0.02, 0.48, -0.52), Vector3(0.06, 0.12, 0.26), Color("fff1c4"))
	head_l.material_override = _flat(Color("fff1c4"), 0.8)
	var head_r := Blocks.visual(n, "HeadR", Vector3(half - 0.02, 0.48, 0.52), Vector3(0.06, 0.12, 0.26), Color("fff1c4"))
	head_r.material_override = _flat(Color("fff1c4"), 0.8)
	var tail_l := Blocks.visual(n, "TailL", Vector3(-half + 0.02, 0.5, -0.55), Vector3(0.05, 0.1, 0.24), Color("e10600"))
	tail_l.material_override = _flat(Color("e10600"), 0.4)
	var tail_r := Blocks.visual(n, "TailR", Vector3(-half + 0.02, 0.5, 0.55), Vector3(0.05, 0.1, 0.24), Color("e10600"))
	tail_r.material_override = _flat(Color("e10600"), 0.4)
	Blocks.visual(n, "Grille", Vector3(half - 0.04, 0.4, 0), Vector3(0.04, 0.12, 0.55), Color("1a1a1c"))
	for side in [-1.0, 1.0]:
		Blocks.visual(n, "Mirror", Vector3(0.85, cabin_y, side * 0.78), Vector3(0.14, 0.1, 0.06), Color("d8d4cc"))
		for along in [-1.15, 1.2]:
			var wx: float = float(along) * (length / 4.6)
			Blocks.visual(n, "Arch", Vector3(wx, 0.38, side * 0.9), Vector3(0.78, 0.18, 0.1), Color("111111"))
			_wheel(n, Vector3(wx, 0.3, side * 0.86))
	# A dirt band along the rocker so the body is not showroom-clean.
	Blocks.visual(n, "Grime", Vector3(0, 0.16, 0), Vector3(length - 0.4, 0.08, 1.66), Color("2a241c"))

func _wheel(parent: Node, at: Vector3) -> void:
	var tire := MeshInstance3D.new()
	tire.name = "Tire"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.3
	cyl.bottom_radius = 0.3
	cyl.height = 0.18
	tire.mesh = cyl
	tire.rotation.x = PI * 0.5
	tire.position = at
	tire.material_override = _flat(Color("141414"), 0.0)
	parent.add_child(tire)
	var hub := MeshInstance3D.new()
	hub.name = "Hub"
	var cap := CylinderMesh.new()
	cap.top_radius = 0.13
	cap.bottom_radius = 0.13
	cap.height = 0.2
	hub.mesh = cap
	hub.rotation.x = PI * 0.5
	hub.position = at + Vector3(0, 0, 0.02 if at.z > 0.0 else -0.02)
	hub.material_override = _flat(Color("c8c6c0"), 0.1)
	parent.add_child(hub)

func _streetlight(node_name: String, at: Vector3) -> void:
	var n := Node3D.new()
	n.name = node_name
	n.position = at
	add_child(n)
	_cyl_local(n, "Pole", Vector3(0, 2.3, 0), 0.07, 4.6, Vector3.ZERO, Color("111114"))
	Blocks.visual(n, "Arm", Vector3(0, 4.55, 0.7), Vector3(0.08, 0.08, 1.5), Color("111114"))
	var head := Blocks.visual(n, "Head", Vector3(0, 4.42, 1.35), Vector3(0.55, 0.12, 0.28), Color("e2ff3d"))
	head.material_override = _flat(Color("e2ff3d"), 1.4)
	var light := OmniLight3D.new()
	light.name = "Light"
	light.position = Vector3(0, 4.2, 1.2)
	light.light_color = Color("fff1c8")
	light.light_energy = 1.3
	light.omni_range = 11.0
	n.add_child(light)

func _cyl_local(parent: Node, node_name: String, at: Vector3, radius: float, length: float, rot: Vector3, color: Color) -> void:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.position = at
	mi.rotation = rot
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = length
	mi.mesh = cyl
	mi.material_override = Blocks.cel(color, 3.0, 0.05)
	parent.add_child(mi)

func _flat(color: Color, emission: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 1.0
	mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	if emission > 0.0:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = emission
	return mat

func _contact_shadow(parent: Node) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "ContactShadow"
	var q := QuadMesh.new()
	q.size = Vector2(1.05, 0.55)
	mi.mesh = q
	mi.rotation.x = -PI * 0.5
	mi.position = Vector3(0, 0.02, 0.04)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0, 0, 0, 0.5)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)

func _shopper(node_name: String, pos: Vector3, tex: Texture2D) -> void:
	var s := Node3D.new()
	s.name = node_name
	s.position = pos
	add_child(s)
	# Generic extra. No name and no lines. The stamp says the sheet is not approved.
	s.set_meta("placeholder", true)
	_cutout(s, "Card", tex, SHOPPER_H, Vector3.ZERO)
	_contact_shadow(s)
	var stamp := Label3D.new()
	stamp.name = "PlaceholderStamp"
	stamp.text = "PLACEHOLDER"
	stamp.font_size = 18
	stamp.modulate = Color("f2e27a")
	stamp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	stamp.position = Vector3(0, 2.05, 0)
	stamp.pixel_size = 0.004
	stamp.outline_size = 6
	s.add_child(stamp)

func _cutout(parent: Node, node_name: String, tex: Texture2D, height: float, at: Vector3) -> Sprite3D:
	var s := Sprite3D.new()
	s.name = node_name
	s.texture = tex
	var hpx := 512.0
	if tex != null:
		hpx = float(tex.get_height())
	s.pixel_size = height / hpx
	s.centered = true
	s.position = at + Vector3(0, height * 0.5, 0)
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.shaded = false
	s.double_sided = true
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.alpha_scissor_threshold = 0.35
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(s)
	return s

func _facade(node_name: String, tex: Texture2D, at: Vector3, size: Vector2) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.position = at
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	mi.material_override = Blocks.cel_textured(Color.WHITE, tex, 3.0, 0.08)
	add_child(mi)
	return mi

func _decal(node_name: String, tex: Texture2D, at: Vector3, size: Vector2) -> Sprite3D:
	var s := Sprite3D.new()
	s.name = node_name
	s.texture = tex
	var hpx := 256.0
	if tex != null:
		hpx = float(tex.get_height())
	s.pixel_size = size.y / hpx
	s.position = at
	s.shaded = false
	s.double_sided = true
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.alpha_scissor_threshold = 0.2
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	s.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	add_child(s)
	return s

func _paint(body: Node, tex: Texture2D, triplanar: bool) -> void:
	var mi: MeshInstance3D = body as MeshInstance3D
	if mi == null:
		for ch in body.get_children():
			if ch is MeshInstance3D:
				mi = ch
				break
	if mi == null or tex == null:
		return
	var mat := Blocks.cel_textured(Color.WHITE, tex, 3.0, 0.16)
	if triplanar:
		mat.set_shader_parameter("triplanar", 1.0)
		mat.set_shader_parameter("triplanar_scale", 0.22)
	mi.material_override = mat

func _omni(node_name: String, at: Vector3, color: Color, energy: float, radius: float) -> void:
	var l := OmniLight3D.new()
	l.name = node_name
	l.position = at
	l.light_color = color
	l.light_energy = energy
	l.omni_range = radius
	add_child(l)

## Painted cab, cargo and wheels on the existing van box. The box collision stays the lane block.
func _van_shape(body: Node3D) -> void:
	var plain: Array = []
	for child in body.get_children():
		if child is MeshInstance3D:
			plain.append(child)
	for child in plain:
		(child as MeshInstance3D).visible = false
	# Box truck in the collision footprint (9 x 2.6 x 4.6). Cab is the west end. The node named Cab stays.
	var cargo := Color("e4dcc8")
	var cab_c := Color("c8c2b4")
	Blocks.visual(body, "Cargo", Vector3(1.15, 0.05, 0), Vector3(6.2, 2.35, 2.35), cargo)
	Blocks.visual(body, "CargoRib", Vector3(1.15, 0.15, 1.16), Vector3(6.0, 0.06, 0.04), cargo.darkened(0.15))
	Blocks.visual(body, "CargoRib2", Vector3(1.15, 0.15, -1.16), Vector3(6.0, 0.06, 0.04), cargo.darkened(0.15))
	# Roll-up cargo face on the east end: ribs, a latch, a step bumper, and a plate.
	for i in 8:
		Blocks.visual(body, "RollRib%d" % i, Vector3(4.24, -0.9 + float(i) * 0.26, 0), Vector3(0.05, 0.05, 2.15), cargo.darkened(0.14))
	Blocks.visual(body, "RollTrackL", Vector3(4.22, 0.05, -1.08), Vector3(0.06, 2.2, 0.06), Color("2a2a2c"))
	Blocks.visual(body, "RollTrackR", Vector3(4.22, 0.05, 1.08), Vector3(0.06, 2.2, 0.06), Color("2a2a2c"))
	Blocks.visual(body, "Latch", Vector3(4.32, -0.05, 0.22), Vector3(0.08, 0.18, 0.1), Color("1a1a1c"))
	Blocks.visual(body, "Step", Vector3(4.38, -1.08, 0), Vector3(0.24, 0.12, 2.25), Color("2a2a2c"))
	var plate := Blocks.visual(body, "Plate", Vector3(4.3, -0.62, 0), Vector3(0.04, 0.22, 0.46), Color("f4efe4"))
	plate.material_override = _flat(Color("f4efe4"), 0.15)
	Blocks.visual(body, "TailL", Vector3(4.28, -0.55, -0.85), Vector3(0.06, 0.18, 0.32), Color("e10600"))
	Blocks.visual(body, "TailR", Vector3(4.28, -0.55, 0.85), Vector3(0.06, 0.18, 0.32), Color("e10600"))
	Blocks.visual(body, "Cab", Vector3(-2.85, -0.15, 0), Vector3(2.15, 1.85, 2.2), cab_c)
	Blocks.visual(body, "Hood", Vector3(-3.85, -0.55, 0), Vector3(1.15, 0.85, 2.05), cab_c.darkened(0.04))
	var wind := Blocks.visual(body, "Windshield", Vector3(-3.55, 0.35, 0), Vector3(0.9, 0.7, 1.9), Color("1a2830"))
	wind.material_override = _flat(Color("9ec4d4"), 0.2)
	Blocks.visual(body, "Grille", Vector3(-4.42, -0.45, 0), Vector3(0.06, 0.35, 1.1), Color("1a1a1c"))
	Blocks.visual(body, "HeadL", Vector3(-4.44, -0.55, -0.7), Vector3(0.06, 0.16, 0.28), Color("fff1c4"))
	Blocks.visual(body, "HeadR", Vector3(-4.44, -0.55, 0.7), Vector3(0.06, 0.16, 0.28), Color("fff1c4"))
	Blocks.visual(body, "Bumper", Vector3(-4.48, -0.95, 0), Vector3(0.1, 0.18, 2.0), Color("2a2a2c"))
	for side in [-1.0, 1.0]:
		Blocks.visual(body, "Mirror", Vector3(-3.2, 0.35, side * 1.25), Vector3(0.22, 0.16, 0.08), Color("111114"))
	for side in [-1.0, 1.0]:
		for along in [-2.8, 2.6]:
			var wheel := MeshInstance3D.new()
			wheel.name = "Wheel"
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.42
			cyl.bottom_radius = 0.42
			cyl.height = 0.28
			wheel.mesh = cyl
			wheel.rotation.x = PI * 0.5
			wheel.position = Vector3(along, -1.12, side * 2.48)
			wheel.material_override = Blocks.cel(Color("1c1c1c"), 3.0, 0.08)
			body.add_child(wheel)
			var hub := MeshInstance3D.new()
			hub.name = "Hub"
			var cap := CylinderMesh.new()
			cap.top_radius = 0.16
			cap.bottom_radius = 0.16
			cap.height = 0.3
			hub.mesh = cap
			hub.rotation.x = PI * 0.5
			hub.position = Vector3(along, -1.12, side * 2.62)
			hub.material_override = Blocks.cel(Color("c8c4bc"), 3.0, 0.04)
			body.add_child(hub)

func _furniture() -> void:
	# Hydrant, boxes, bollards, a bench, and wires. All visual, on the curb line.
	var hydrant := Blocks.visual(self, "Hydrant", Vector3(136.4, 0.42, 6.7), Vector3(0.28, 0.55, 0.22), Color("e10600"))
	hydrant.material_override = _flat(Color("e10600"), 0.15)
	Blocks.visual(self, "NewsBox", Vector3(144.2, 0.55, 6.45), Vector3(0.45, 0.7, 0.35), Color("1a1a1c"))
	Blocks.visual(self, "Bench", Vector3(151.5, 0.38, 5.7), Vector3(1.5, 0.08, 0.42), Color("5a4638"))
	Blocks.visual(self, "BenchLegL", Vector3(150.9, 0.2, 5.7), Vector3(0.08, 0.32, 0.36), Color("2a2a2c"))
	Blocks.visual(self, "BenchLegR", Vector3(152.1, 0.2, 5.7), Vector3(0.08, 0.32, 0.36), Color("2a2a2c"))
	for i in 8:
		Blocks.visual(self, "Bollard%d" % i, Vector3(133.0 + i * 5.2, 0.38, 6.85), Vector3(0.14, 0.62, 0.14), Color("d8d4cc"))
	for i in 6:
		var puddle := Blocks.visual(self, "Puddle%d" % i, Vector3(134.0 + i * 6.5, 0.02, 9.5 + (i % 2) * 1.2), Vector3(1.4, 0.015, 0.7), Color("1a1c22"))
		puddle.material_override = _flat(Color(0.15, 0.16, 0.18, 0.0), 0.0)
		var pm := puddle.material_override as StandardMaterial3D
		pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		pm.albedo_color = Color(0.12, 0.13, 0.16, 0.55)
	# A wire run down the street, high enough to clear a truck.
	for i in 5:
		_cyl("Wire%d" % i, Vector3(150.0, 7.2 - i * 0.15, 8.5), 0.015, 48.0, Vector3(0, 0, PI * 0.5), Color("1a1a1c"))
	_cyl("WireDrop", Vector3(140.0, 5.2, 6.6), 0.012, 4.0, Vector3.ZERO, Color("1a1a1c"))

func _alley_dress() -> void:
	for i in 9:
		Blocks.visual(self, "PierN%d" % i, Vector3(86.0 + i * 4.6, 4.0, 22.18), Vector3(0.32, 7.6, 0.28), Color("4a3028"))
		Blocks.visual(self, "PierS%d" % i, Vector3(86.0 + i * 4.6, 4.0, 35.95), Vector3(0.32, 7.6, 0.22), Color("3a2822"))
	for i in 6:
		_alley_window("AlleyWinN%d" % i, Vector3(89.0 + i * 6.2, 4.6, 22.12))
		_alley_window("AlleyWinS%d" % i, Vector3(91.0 + i * 6.0, 4.4, 35.9))
	# Fire escape on the north wall, clear of the dock ledge.
	for i in 3:
		var y := 2.4 + i * 1.8
		Blocks.visual(self, "Escape%d" % i, Vector3(118.5, y, 22.45), Vector3(2.4, 0.06, 0.7), Color("2a2a2c"))
		Blocks.visual(self, "EscapeRail%d" % i, Vector3(118.5, y + 0.5, 22.75), Vector3(2.4, 0.04, 0.04), Color("1a1a1c"))
	Blocks.visual(self, "EscapeLadder", Vector3(119.6, 3.6, 22.6), Vector3(0.08, 5.2, 0.08), Color("1a1a1c"))
	# A back door with a practical. The other doors stay dark.
	Blocks.visual(self, "BackDoor", Vector3(102.0, 1.2, 22.16), Vector3(1.05, 2.15, 0.08), Color("1a120e"))
	var bulb := Blocks.visual(self, "BackDoorBulb", Vector3(102.0, 2.55, 22.4), Vector3(0.16, 0.1, 0.16), Color("ffd8a0"))
	bulb.material_override = _flat(Color("ffd8a0"), 1.8)
	_omni("BackDoorLight", Vector3(102.0, 2.3, 23.4), Color("ffb060"), 1.6, 7.0)
	_omni("AlleyCool", Vector3(112.0, 4.2, 31.5), Color("9fb4c8"), 0.22, 10.0)
	_bill(self, "AlleyGraffN", Vector3(108.5, 2.6, 22.16), Vector2(2.2, 1.3), GRAFF, 0.0, false)
	_bill(self, "AlleyGraffS", Vector3(96.0, 3.2, 35.95), Vector2(1.8, 1.1), GRAFF, PI, false)
	# Extra dumpster and trash, visual, against the walls.
	Blocks.visual(self, "DumpsterB", Vector3(120.5, 0.7, 34.4), Vector3(2.4, 1.3, 1.4), Color("2f4a38"))
	Blocks.visual(self, "AlleyTrash", Vector3(99.2, 0.22, 33.8), Vector3(0.7, 0.35, 0.5), Color("1a1a1c"))
	Blocks.visual(self, "AlleyBag", Vector3(107.4, 0.18, 23.4), Vector3(0.4, 0.28, 0.32), Color("e10600"))
	for i in 4:
		var puddle := Blocks.visual(self, "AlleyPuddle%d" % i, Vector3(90.0 + i * 8.0, 0.02, 29.4), Vector3(1.6, 0.012, 0.8), Color("111318"))
		var pm := StandardMaterial3D.new()
		pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		pm.albedo_color = Color(0.1, 0.11, 0.13, 0.6)
		pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		puddle.material_override = pm
	for i in 4:
		_cyl("AlleyWire%d" % i, Vector3(100.0 + i * 6.0, 6.6, 29.0), 0.012, 12.0, Vector3(PI * 0.5, 0, 0), Color("111114"))
	_cyl("AlleyWireRun", Vector3(104.0, 6.9, 27.5), 0.015, 36.0, Vector3(0, 0, PI * 0.5), Color("111114"))

func _alley_window(node_name: String, at: Vector3) -> void:
	var glass := Blocks.visual(self, node_name, at, Vector3(0.9, 1.15, 0.05), Color("1a2228"))
	glass.material_override = _flat(Color("243038"), 0.08)
	Blocks.visual(self, node_name + "Frame", at + Vector3(0, 0, 0.04), Vector3(1.08, 1.32, 0.04), Color("2a2420"))
	Blocks.visual(self, node_name + "Sill", at + Vector3(0, -0.66, 0.1), Vector3(1.15, 0.06, 0.16), Color("4a4038"))

func _dress_dumpster(body: Node3D) -> void:
	for child in body.get_children():
		if child is MeshInstance3D:
			(child as MeshInstance3D).visible = false
	_bill(body, "SideS", Vector3(0.0, 0.02, 0.82), Vector2(2.52, 1.28), DUMPSTER_ART, 0.0, false)
	_bill(body, "SideN", Vector3(0.0, 0.02, -0.82), Vector2(2.52, 1.28), DUMPSTER_ART, PI, false)
	_bill(body, "SideE", Vector3(1.32, 0.02, 0.0), Vector2(1.52, 1.28), DUMPSTER_ART, PI * 0.5, false)
	_bill(body, "SideW", Vector3(-1.32, 0.02, 0.0), Vector2(1.52, 1.28), DUMPSTER_ART, -PI * 0.5, false)
	Blocks.visual(body, "Lid", Vector3(0.0, 0.72, 0.0), Vector3(2.62, 0.1, 1.62), Color("2c3130"))

func _alley_pipes() -> void:
	_cyl("AlleyPipe", Vector3(104.0, 6.35, 22.02), 0.08, 40.0, Vector3(0.0, 0.0, PI * 0.5), Color("8d969c"))
	_cyl("AlleyPipeSouth", Vector3(104.0, 6.15, 35.98), 0.07, 36.0, Vector3(0.0, 0.0, PI * 0.5), Color("7e888e"))
	for i in 4:
		_cyl("Downspout%d" % i, Vector3(90.0 + i * 9.0, 3.5, 22.16), 0.06, 5.4, Vector3.ZERO, Color("6e787e"))
		Blocks.visual(self, "PipeBracket%d" % i, Vector3(90.0 + i * 9.0, 5.4, 22.2), Vector3(0.16, 0.1, 0.22), Color("4a403c"))

func _alley_crates() -> void:
	# Visual only, against the walls, so the lane block stays the van.
	_crate("CrateA", Vector3(98.0, 0.34, 24.55), 0.68)
	_crate("CrateB", Vector3(98.35, 0.92, 24.4), 0.48)
	_crate("CrateC", Vector3(109.4, 0.4, 25.15), 0.8)
	_crate("CrateD", Vector3(118.6, 0.36, 30.85), 0.7)
	_crate("CrateE", Vector3(118.95, 1.05, 30.7), 0.46)

func _crate(node_name: String, at: Vector3, size: float) -> void:
	var box := Blocks.visual(self, node_name, at, Vector3(size, size, size), Color("8a5a32"))
	box.material_override = Blocks.cel_textured(Color.WHITE, CRATE, 3.0, 0.1)

func _alley_lamps() -> void:
	_sconce("Sconce96", Vector3(96.0, 4.7, 22.35), 0.0)
	_sconce("Sconce110", Vector3(110.0, 4.7, 22.35), 0.0)
	_sconce("Sconce122", Vector3(122.0, 4.55, 35.65), PI)

func _sconce(node_name: String, at: Vector3, yaw: float) -> void:
	var n := Node3D.new()
	n.name = node_name
	n.position = at
	n.rotation.y = yaw
	add_child(n)
	Blocks.visual(n, "Arm", Vector3(0, 0, 0.2), Vector3(0.08, 0.08, 0.4), Color("2c2a28"))
	Blocks.visual(n, "Hood", Vector3(0, -0.1, 0.42), Vector3(0.46, 0.14, 0.28), Color("3a342c"))
	var bulb := Blocks.visual(n, "Bulb", Vector3(0, -0.2, 0.42), Vector3(0.18, 0.06, 0.16), Color("ffe0b0"))
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("ffe2b8")
	mat.emission_enabled = true
	mat.emission = Color("ffb060")
	mat.emission_energy_multiplier = 1.6
	bulb.material_override = mat
	var light := OmniLight3D.new()
	light.name = "Light"
	light.position = Vector3(0, -0.45, 0.7)
	light.light_color = Color("ffb080")
	light.light_energy = 1.15
	light.omni_range = 8.0
	n.add_child(light)

func _cyl(node_name: String, at: Vector3, radius: float, length: float, rot: Vector3, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.position = at
	mi.rotation = rot
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = length
	mi.mesh = cyl
	mi.material_override = Blocks.cel(color, 3.0, 0.06)
	add_child(mi)
	return mi

func _bill(parent: Node, node_name: String, at: Vector3, size: Vector2, tex: Texture2D, yaw: float, flip_x: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.position = at
	mi.rotation.y = yaw
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.albedo_color = Color.WHITE
	mat.roughness = 1.0
	mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	# A little self-light so the painting still reads in the alley shade.
	mat.emission_enabled = true
	mat.emission = Color(0.45, 0.4, 0.34)
	mat.emission_energy_multiplier = 0.28
	if flip_x:
		mat.uv1_scale = Vector3(-1, 1, 1)
		mat.uv1_offset = Vector3(1, 0, 0)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func _backdrop(node_name: String, at: Vector3, size: Vector2, tex: Texture2D, yaw: float) -> MeshInstance3D:
	var mi := _bill(self, node_name, at, size, tex, yaw, false)
	var mat := mi.material_override as StandardMaterial3D
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.emission_enabled = false
	return mi

## The screen nodes p2_run.gd borrows, by key.
func screen(key: String) -> Node3D:
	return get_node_or_null({"meter": "ScreenMeter", "bus": "ScreenBusShelter", "store": "ScreenStore"}.get(key, "")) as Node3D
