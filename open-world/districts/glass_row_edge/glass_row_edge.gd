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
const KIT_SHADER := preload("res://districts/glass_row_edge/kit/au_kit.gdshader")
const COMM_TEX := preload("res://districts/glass_row_edge/kit/commercial-colormap.png")
const CAR_TEX := preload("res://districts/glass_row_edge/kit/car-colormap.png")
const ROAD_TEX := preload("res://districts/glass_row_edge/kit/roads-colormap.png")
const BLDG_A := preload("res://districts/glass_row_edge/kit/building-a.glb")
const BLDG_C := preload("res://districts/glass_row_edge/kit/building-c.glb")
const BLDG_E := preload("res://districts/glass_row_edge/kit/building-e.glb")
const BLDG_G := preload("res://districts/glass_row_edge/kit/building-g.glb")
const BLDG_I := preload("res://districts/glass_row_edge/kit/building-i.glb")
const BLDG_K := preload("res://districts/glass_row_edge/kit/building-k.glb")
const BLDG_SKY_A := preload("res://districts/glass_row_edge/kit/building-skyscraper-a.glb")
const BLDG_SKY_C := preload("res://districts/glass_row_edge/kit/building-skyscraper-c.glb")
const BLDG_FAR := preload("res://districts/glass_row_edge/kit/low-detail-building-wide-a.glb")
const CAR_SEDAN := preload("res://districts/glass_row_edge/kit/sedan.glb")
const CAR_HATCH := preload("res://districts/glass_row_edge/kit/hatchback-sports.glb")
const CAR_VAN := preload("res://districts/glass_row_edge/kit/van.glb")
const CAR_TRUCK := preload("res://districts/glass_row_edge/kit/delivery.glb")
const PROP_DUMPSTER := preload("res://districts/glass_row_edge/kit/dumpster.glb")
const PROP_LAMP := preload("res://districts/glass_row_edge/kit/light-curved.glb")
const PROP_BARRIER := preload("res://districts/glass_row_edge/kit/construction-barrier.glb")
const PROP_CONE := preload("res://districts/glass_row_edge/kit/construction-cone.glb")
const PROP_POLE := preload("res://districts/glass_row_edge/kit/electricity-pole.glb")
const PROP_WIRES := preload("res://districts/glass_row_edge/kit/electricity-wires.glb")
const PROP_SIGNAL := preload("res://districts/glass_row_edge/kit/traffic-light.glb")
const PROP_BENCH := preload("res://districts/glass_row_edge/kit/bench.glb")

var _kit_mats := {}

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
	_grit()
	_tomorrow()

func _process(_delta: float) -> void:
	var t := float(Time.get_ticks_msec()) * 0.001
	for n in get_tree().get_nodes_in_group("hover_bob"):
		var craft := n as Node3D
		var hull := craft.get_node_or_null("Body") as Node3D
		if hull == null:
			continue
		var phase := float(craft.get_meta("bob_phase", 0.0))
		var base := float(craft.get_meta("hover_base", 0.86))
		hull.position.y = base + sin(t * 1.55 + phase) * 0.045
	var train := get_node_or_null("MonoTrain") as Node3D
	if train != null:
		var held := float(train.get_meta("hold_u", -1.0))
		var u := held if held >= 0.0 else fposmod(t * 0.028, 1.0)
		_place_train(train, u)

func _tomorrow() -> void:
	# Fins, shades, dishes and glowing strips on the kit roofs. World space, so they are not scaled with a building.
	_rig(131.2, 11.4, 3.35, 1.0, Color("e2ff3d"))
	# Roof gear only. The shop sign sits on this face.
	_roof_kit(142.6, 8.7, 1.1, Color("e10600"))
	_rig(154.2, 14.4, 3.5, 1.0, Color("e2ff3d"))
	_rig(161.2, 7.1, 2.7, 1.0, Color("e8e6e2"))
	_rig(168.2, 10.1, 3.2, 1.0, Color("e10600"))
	_rig(141.8, 12.3, 16.0, -1.0, Color("e2ff3d"))
	_rig(160.8, 16.4, 16.4, -1.0, Color("e10600"))
	_rig(96.0, 9.2, 22.55, 1.0, Color("e2ff3d"))
	_rig(112.0, 10.2, 35.6, -1.0, Color("e10600"))
	_boutique_shades()
	_monorail()

func _roof_kit(x: float, roof_y: float, z: float, accent: Color) -> void:
	_box(self, "Pod", Vector3(x, roof_y + 0.4, z), Vector3(1.4, 0.75, 1.15), _flat(Color("e8e6e2"), 0.25))
	var dish := _box(self, "Dish", Vector3(x + 1.3, roof_y + 0.7, z), Vector3(1.2, 0.08, 1.2), _flat(Color("121214"), 0.0))
	dish.rotation.x = 0.45
	_cyl("MastShop", Vector3(x - 0.8, roof_y + 1.4, z), 0.04, 2.2, Vector3.ZERO, Color("121214"))
	var ring := MeshInstance3D.new()
	ring.name = "ShopRing"
	var tor := TorusMesh.new()
	tor.inner_radius = 0.38
	tor.outer_radius = 0.52
	ring.mesh = tor
	ring.position = Vector3(x + 0.2, roof_y + 1.8, z)
	ring.material_override = _flat(accent, 0.8)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring)

func _boutique_shades() -> void:
	var ink := _flat(Color("121214"), 0.0)
	for i in 4:
		var slat := _box(self, "LumenShade", Vector3(143.4, 5.05 + float(i) * 0.52, 3.7), Vector3(8.4, 0.1, 1.45), ink)
		slat.rotation.x = 0.14
	_box(self, "LumenCheekL", Vector3(139.15, 5.85, 3.45), Vector3(0.1, 2.3, 1.15), ink)
	_box(self, "LumenCheekR", Vector3(147.65, 5.85, 3.45), Vector3(0.1, 2.3, 1.15), ink)

## A shallow curve along the north sidewalk, high enough to clear the shades.
func _rail_at(u: float) -> Vector3:
	var x := 128.0 + u * 48.0
	var z := 6.0 + sin(u * PI) * 2.4
	var y := 7.5 + sin(u * PI) * 1.35
	return Vector3(x, y, z)

func _monorail() -> void:
	var steps := 16
	var chrome := _flat(Color("e8e6e2"), 0.28)
	var stripe := _flat(Color("e2ff3d"), 0.45)
	var ink := _flat(Color("121214"), 0.05)
	for i in steps:
		var u0 := float(i) / float(steps)
		var u1 := float(i + 1) / float(steps)
		var a := _rail_at(u0)
		var b := _rail_at(u1)
		var mid := (a + b) * 0.5
		var delta := b - a
		var span := delta.length()
		var beam := _box(self, "Rail", mid, Vector3(span, 0.32, 0.86), chrome)
		_aim_x(beam, delta)
		var band := _box(self, "RailBand", mid + Vector3(0.0, 0.18, 0.0), Vector3(span * 0.94, 0.05, 0.16), stripe)
		_aim_x(band, delta)
		if i % 4 == 0:
			var pylon := _cyl("Pylon%d" % i, Vector3(mid.x, mid.y * 0.5, mid.z), 0.18, mid.y, Vector3.ZERO, Color("e8e6e2"))
			pylon.material_override = chrome
			_box(self, "PylonCap", Vector3(mid.x, mid.y - 0.22, mid.z), Vector3(1.15, 0.12, 1.35), ink)
	var train := Node3D.new()
	train.name = "MonoTrain"
	add_child(train)
	var shell := _paint_metal(Color("e07a62"))
	_box(train, "Nose", Vector3(1.85, 0.38, 0.0), Vector3(1.5, 0.62, 1.05), _paint_metal(Color("f4efe4")))
	_box(train, "Cabin", Vector3(0.1, 0.55, 0.0), Vector3(2.5, 1.05, 1.28), shell)
	_box(train, "Tail", Vector3(-1.55, 0.42, 0.0), Vector3(1.2, 0.72, 1.12), shell)
	_box(train, "Window", Vector3(0.25, 0.82, 0.0), Vector3(1.55, 0.24, 1.36), _flat(Color("143038"), 0.25))
	_box(train, "Stripe", Vector3(0.05, 0.18, 0.0), Vector3(4.9, 0.08, 1.38), _flat(Color("e2ff3d"), 0.55))
	_box(train, "Fin", Vector3(-2.05, 1.05, 0.0), Vector3(0.08, 0.62, 0.55), _flat(Color("e10600"), 0.5))
	_place_train(train, 0.42)

func _place_train(train: Node3D, u: float) -> void:
	var pos := _rail_at(u)
	var ahead := _rail_at(fposmod(u + 0.03, 1.0))
	train.position = pos + Vector3(0.0, 0.22, 0.0)
	var dir := ahead - pos
	dir.y = 0.0
	_aim_x(train, dir)

func _aim_x(node: Node3D, dir: Vector3) -> void:
	if dir.length() < 0.001:
		return
	var d := dir.normalized()
	var side := Vector3.UP.cross(d)
	if side.length() < 0.001:
		side = Vector3.RIGHT
	side = side.normalized()
	var up := d.cross(side).normalized()
	node.basis = Basis(d, up, side)

func _rig(x: float, roof_y: float, face_z: float, face: float, accent: Color) -> void:
	var ink := _flat(Color("121214"), 0.0)
	var chrome := _flat(Color("e8e6e2"), 0.3)
	var glow := _flat(accent, 1.1)
	# Deep brise-soleil on the street face. The fins project far enough to read from the sidewalk.
	var shade_y := 2.85
	for i in 5:
		var slat := _box(self, "Louver", Vector3(x, shade_y + float(i) * 0.58, face_z + face * 0.72), Vector3(4.6, 0.11, 1.35), ink)
		slat.rotation.x = face * 0.16
	_box(self, "ShadeCheekL", Vector3(x - 2.25, shade_y + 1.15, face_z + face * 0.55), Vector3(0.1, 2.55, 1.05), ink)
	_box(self, "ShadeCheekR", Vector3(x + 2.25, shade_y + 1.15, face_z + face * 0.55), Vector3(0.1, 2.55, 1.05), ink)
	_box(self, "GlowPanel", Vector3(x + 0.4, 2.35, face_z + face * 0.16), Vector3(1.6, 0.36, 0.06), glow)
	# Roof pod, dish, antenna, ring.
	_box(self, "Pod", Vector3(x - 0.6, roof_y + 0.35, face_z - face * 1.4), Vector3(1.3, 0.7, 1.1), chrome)
	var dish := _box(self, "Dish", Vector3(x + 1.1, roof_y + 0.55, face_z - face * 1.6), Vector3(1.1, 0.08, 1.1), ink)
	dish.rotation.x = 0.4
	_cyl(self.name + "Mast%d" % int(x), Vector3(x, roof_y + 1.3, face_z - face * 0.8), 0.04, 2.4, Vector3.ZERO, Color("121214"))
	var ring := MeshInstance3D.new()
	ring.name = "Ring"
	var tor := TorusMesh.new()
	tor.inner_radius = 0.42
	tor.outer_radius = 0.55
	ring.mesh = tor
	ring.position = Vector3(x + 0.2, roof_y + 1.6, face_z - face * 0.4)
	ring.rotation.z = 0.3
	ring.material_override = _flat(accent, 0.7)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring)
	# A short conduit down the face.
	_box(self, "Conduit", Vector3(x - 1.6, roof_y * 0.45, face_z + face * 0.08), Vector3(0.08, roof_y * 0.7, 0.08), chrome)

func _grit() -> void:
	# Xerox the shop wall and the ground so the plaza and the door carry the same grain as the kit.
	var shop := get_node_or_null("BldgLumen/Mass") as MeshInstance3D
	if shop != null:
		shop.material_override = _kit_mat(STUCCO, Color("1a1814"), Color("f4f0e6"), 0.6)
	var walk := get_node_or_null("Sidewalk") as MeshInstance3D
	if walk != null:
		walk.material_override = _kit_mat(WALK, Color("2a2824"), Color("f4f0e6"), 0.85)
	_xerox_body("PlazaFloor", _kit_mat(ASPHALT, Color("101214"), Color("3a3e44"), 0.9))
	# Wheatpaste. Flat color, no words, torn with a black strip.
	_paste("PasteDoorY", Vector3(138.6, 1.65, 2.8), Vector2(0.55, 0.8), 0.0, Color("e2ff3d"))
	_paste("PasteDoorR", Vector3(139.7, 1.35, 2.8), Vector2(0.42, 0.55), 0.0, Color("e10600"))
	_paste("PasteShopR", Vector3(146.8, 1.7, 2.75), Vector2(0.7, 0.95), 0.0, Color("e10600"))
	_paste("PasteSouth", Vector3(150.5, 2.4, 15.95), Vector2(1.1, 1.4), 0.0, Color("e2ff3d"))
	var south_awn := Blocks.visual(self, "SouthAwning", Vector3(150.5, 3.35, 15.85), Vector3(3.4, 0.07, 0.85), Color("e10600"))
	south_awn.material_override = _flat(Color("e10600"), 0.25)
	# Alley walls, the dock face, and the garage face.
	_paste("PasteAlleyA", Vector3(96.0, 2.3, 35.7), Vector2(1.0, 1.3), PI, Color("e10600"))
	_paste("PasteAlleyB", Vector3(108.0, 1.8, 35.7), Vector2(0.8, 1.1), PI, Color("e2ff3d"))
	_paste("PasteAlleyC", Vector3(118.0, 2.6, 22.55), Vector2(0.9, 1.2), 0.0, Color("e2ff3d"))
	_bill(self, "AlleyGraffExtra", Vector3(100.5, 2.1, 35.72), Vector2(1.4, 1.0), GRAFF, PI, false)
	_paste("PasteDock", Vector3(108.0, 0.85, 26.48), Vector2(1.2, 0.7), 0.0, Color("e10600"))
	for i in 5:
		var dock_c := Color("e10600") if i % 2 == 0 else Color("e2ff3d")
		_paste("DockPaste%d" % i, Vector3(100.5 + float(i) * 3.4, 0.72, 26.5), Vector2(1.15, 0.8), 0.0, dock_c)
	_paste("PasteGarage", Vector3(114.0, 1.7, 31.32), Vector2(1.3, 0.9), PI, Color("e2ff3d"))
	for i in 4:
		var gar_c := Color("e2ff3d") if i % 2 == 0 else Color("e10600")
		_paste("GarPaste%d" % i, Vector3(107.5 + float(i) * 3.2, 1.55, 31.28), Vector2(1.2, 1.05), PI, gar_c)
	# The east end of the garage deck is the flat face in the wide alley shot.
	for i in 3:
		var end_c := Color("e10600") if i % 2 == 0 else Color("e2ff3d")
		var end_board := Blocks.visual(self, "GarEnd%d" % i, Vector3(120.16, 0.85 + float(i) * 0.55, 33.2), Vector3(0.04, 0.48, 0.9), end_c)
		end_board.material_override = _flat(end_c, 0.22)
	for i in 7:
		var hz := Color("e2ff3d") if i % 2 == 0 else Color("121214")
		var edge := Blocks.visual(self, "GarHazard%d" % i, Vector3(120.18, 0.4, 31.8 + float(i) * 0.5), Vector3(0.05, 0.14, 0.42), hz)
		edge.material_override = _flat(hz, 0.2)
	_paste("GarNearR", Vector3(118.2, 1.35, 31.15), Vector2(2.2, 1.7), PI, Color("e10600"))
	_paste("GarNearY", Vector3(118.2, 1.15, 31.12), Vector2(1.1, 0.7), PI, Color("e2ff3d"))
	for i in 8:
		var hz := Color("e2ff3d") if i % 2 == 0 else Color("121214")
		var band := Blocks.visual(self, "DockHazard%d" % i, Vector3(105.0 + float(i) * 1.5, 1.18, 26.42), Vector3(0.7, 0.1, 0.08), hz)
		band.material_override = _flat(hz, 0.25)
	for i in 5:
		var stain := _decal("DockGrime%d" % i, GRIME, Vector3(106.0 + float(i) * 2.2, 0.7, 26.46), Vector2(0.9, 0.7))
		stain.rotation.y = 0.0
	for i in 4:
		var bag := Blocks.visual(self, "Litter%d" % i, Vector3(134.0 + float(i) * 6.0, 0.12, 6.9), Vector3(0.32, 0.16, 0.24), Color("121214") if i % 2 == 0 else Color("e10600"))
		bag.material_override = _flat(Color("121214") if i % 2 == 0 else Color("e10600"), 0.0)
	for i in 4:
		var oil := Blocks.visual(self, "Oil%d" % i, Vector3(136.0 + float(i) * 7.0, 0.025, 10.2), Vector3(1.3, 0.015, 0.7), Color("0c0c0e"))
		var om := StandardMaterial3D.new()
		om.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		om.albedo_color = Color(0.05, 0.05, 0.06, 0.72)
		om.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		oil.material_override = om

func _paste(node_name: String, at: Vector3, size: Vector2, yaw: float, paper: Color) -> void:
	var board := Blocks.visual(self, node_name, at, Vector3(size.x, size.y, 0.02), paper)
	board.rotation.y = yaw
	board.material_override = _flat(paper, 0.2)
	var tear := Blocks.visual(self, node_name + "Tear", at + Vector3(size.x * 0.18, -size.y * 0.32, 0.02), Vector3(size.x * 0.4, 0.05, 0.012), Color("121214"))
	tear.rotation.y = yaw
	tear.material_override = _flat(Color("121214"), 0.0)

func _xerox_body(node_name: String, mat: Material) -> void:
	var body := get_node_or_null(node_name)
	if body == null:
		return
	if body is MeshInstance3D:
		(body as MeshInstance3D).material_override = mat
		return
	for ch in body.get_children():
		if ch is MeshInstance3D:
			(ch as MeshInstance3D).material_override = mat
			return

func _alley() -> void:
	# the alley floor from the pack edge (x 82) to the plaza, flush with the apron (top y = 0)
	Blocks.solid(self, "AlleyFloor", Vector3(104.0, -0.5, 29.0), Vector3(44.0, 1.0, 14.0), ALLEY, Vector3.ZERO, 0.04)
	# the back walls of Glass Row (north) and the garage block (south)
	# Collision only. The visible walls are kit buildings with doors and windows.
	var wall_n := Blocks.solid(self, "AlleyWallNorth", Vector3(104.0, 4.0, 21.7), Vector3(44.0, 8.0, 0.6), BACKS)
	var wall_s := Blocks.solid(self, "AlleyWallSouth", Vector3(104.0, 4.0, 36.3), Vector3(44.0, 8.0, 0.6), BACKS)
	_hide_meshes(wall_n)
	_hide_meshes(wall_s)
	_alley_fronts()
	Blocks.visual(self, "AlleyLane", Vector3(104.0, 0.03, 29.0), Vector3(40.0, 0.02, 0.18), Color("e2ff3d"))
	_omni("AlleyLamp", Vector3(104.0, 5.6, 29.0), Color("e2ff3d"), 1.15, 16.0)
	_alley_dress()
	# the van in the middle lane: you cannot go straight through
	Blocks.solid(self, "DeliveryVan", Vector3(112.0, 1.3, 29.0), Vector3(9.0, 2.6, 4.6), Color("e8e4dc"))
	_wall_sign("VanLabel", "KEEP CLEAR", Vector3(112.0, 1.7, 31.55), Vector2(2.4, 0.28), 0.0, Color("e10600"))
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
	_wall_sign("DockSign", "LOADING", Vector3(110.0, 3.3, 22.22), Vector2(1.6, 0.32), 0.0, Color("e10600"))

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
	_grade_ground(floor, Color("4a4e54"), 0.45)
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
	tag.modulate = Color("e2ff3d")
	tag.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	tag.outline_size = 0
	tag.position = Vector3(0, 2.55, 0.42)
	Blocks.visual(kiosk, "KioskPlate", Vector3(0, 2.55, 0.36), Vector3(1.2, 0.32, 0.04), Color("121214"))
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
	_hide_meshes(Blocks.solid(self, "PlazaMouthNorth", Vector3(127.0, 4.0, 11.0), Vector3(2.0, 8.0, 21.4), BACKS))
	_hide_meshes(Blocks.solid(self, "PlazaMouthSouth", Vector3(127.0, 4.0, 43.3), Vector3(2.0, 8.0, 14.0), BACKS))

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
	var far_ink := Color("2a2c30")
	var far_paper := Color("d8d6d2")
	_kit_stand("MidA", BLDG_SKY_A, Vector3(132.0, 0.0, -8.0), 0.4, 18.0, _kit_mat(COMM_TEX, far_ink, far_paper, 0.12))
	_kit_stand("MidB", BLDG_FAR, Vector3(146.0, 0.0, -11.0), -0.2, 14.0, _kit_mat(COMM_TEX, far_ink, Color("e8e6e2"), 0.1))
	_kit_stand("MidC", BLDG_SKY_C, Vector3(160.0, 0.0, -7.5), 0.15, 22.0, _kit_mat(COMM_TEX, far_ink, far_paper, 0.1))
	_kit_stand("MidD", BLDG_I, Vector3(172.0, 0.0, -12.5), 0.6, 16.0, _kit_mat(COMM_TEX, far_ink, Color("e8e6e2"), 0.08))
	_haze("HazeNear", Vector3(150.0, 12.0, -15.0), Vector2(80.0, 22.0), Color(0.78, 0.7, 0.78, 0.22))
	# The card starts low enough that the mid buildings cover its feet and the towers rise between them.
	_backdrop("SkylinePlaza", Vector3(150.0, 16.0, -20.0), Vector2(96.0, 20.0), SKYLINE, 0.0)
	_haze("HazeFar", Vector3(150.0, 18.0, -18.5), Vector2(90.0, 16.0), Color(0.85, 0.75, 0.8, 0.16))
	_kit_stand("AlleyEnd", BLDG_K, Vector3(74.0, 0.0, 29.0), PI * 0.5, 12.0, _kit_mat(COMM_TEX, Color("121214"), Color("f4f0e6"), 0.16))
	_backdrop("SkyAlley", Vector3(71.5, 15.5, 29.0), Vector2(34.0, 13.0), SKYLINE, -PI * 0.5)

## Asphalt, a raised sidewalk, a curb, a worn crosswalk. Visual only, so the skate line stays on the floor slab.
func _street() -> void:
	var walk := Blocks.visual(self, "Sidewalk", Vector3(146.0, WALK_Y * 0.5, 4.15), Vector3(28.0, WALK_Y, 4.1), Color("f4f0e6"))
	walk.material_override = Blocks.cel_textured(Color("f4f0e6"), WALK, 3.0, 0.04)
	var walk_mat := walk.material_override as ShaderMaterial
	walk_mat.set_shader_parameter("triplanar", 1.0)
	walk_mat.set_shader_parameter("triplanar_scale", 0.55)
	walk_mat.set_shader_parameter("texture_mix", 0.28)
	var curb := Blocks.visual(self, "Curb", Vector3(146.0, 0.1, 6.28), Vector3(48.0, 0.18, 0.28), Color("e2ff3d"))
	curb.material_override = _flat(Color("e2ff3d"), 0.45)
	for i in 18:
		var stripe := Blocks.visual(self, "Hazard%d" % i, Vector3(124.0 + float(i) * 2.4, 0.04, 6.55), Vector3(0.9, 0.02, 0.22), Color("e2ff3d") if i % 2 == 0 else Color("121214"))
		stripe.material_override = _flat(Color("e2ff3d") if i % 2 == 0 else Color("121214"), 0.2)
	for i in 7:
		var stripe := Blocks.visual(self, "Crosswalk%d" % i, Vector3(142.2 + i * 0.85, 0.025, 9.2), Vector3(0.42, 0.02, 3.4), Color("e8e4da"))
		stripe.material_override = _flat(Color("f4f1ea"), 0.0)
	for i in 5:
		var g := _decal("StreetGrime%d" % i, GRIME, Vector3(136.0 + i * 5.5, 0.04, 11.0 + (i % 2) * 1.6), Vector2(1.6, 0.9))
		g.rotation.x = -PI * 0.5
	_car("ParkedA", Vector3(132.4, 0.0, 8.6), 0.12, Color("2a9d96"), "sedan")
	_car("ParkedB", Vector3(158.5, 0.0, 8.8), -0.06, Color("f3efe4"), "hatch")
	_car("ParkedD", Vector3(170.5, 0.0, 9.4), 0.04, Color("8fd4b0"), "van")
	_car("ParkedE", Vector3(149.0, 0.0, 10.5), -0.1, Color("e2c56a"), "hatch")
	_car("ParkedF", Vector3(164.6, 0.0, 11.15), 0.08, Color("c6b0d4"), "sedan")
	_streetlight("LampA", Vector3(134.0, 0.0, 6.55))
	_streetlight("LampB", Vector3(148.0, 0.0, 6.55))
	_streetlight("LampC", Vector3(162.0, 0.0, 6.55))
	_streetlight("LampD", Vector3(174.0, 0.0, 14.6))
	_furniture()
	Blocks.visual(self, "TrashCan", Vector3(139.6, 0.38, 6.05), Vector3(0.42, 0.62, 0.42), Color("1a1a1c"))
	Blocks.visual(self, "TrashBag", Vector3(140.15, 0.22, 6.15), Vector3(0.38, 0.28, 0.32), Color("111111"))
	var bag := get_node("TrashBag") as MeshInstance3D
	bag.material_override = _flat(Color("e10600"), 0.0)

## The north block. Lumen & Linen keeps its painted facade and sign. The other buildings are CC0 kit meshes.
func _block() -> void:
	var ink := Color("121214")
	var paper := Color("f4f0e6")
	var cool := Color("e4e6ea")
	_kit_face("BldgBrick", BLDG_G, 131.2, 3.15, 11.5, 0.0, true, _kit_mat(COMM_TEX, ink, paper, 0.7))
	_bldg("BldgLumen", 142.6, 2.55, 13.2, 8.4, 2.6, STUCCO, Color("f4f0e6"), 2, 4)
	_kit_face("BldgConcrete", BLDG_I, 154.2, 3.35, 14.5, 0.0, true, _kit_mat(COMM_TEX, ink, cool, 0.65))
	_kit_face("BldgMetal", BLDG_C, 161.2, 2.55, 7.2, 0.0, true, _kit_mat(COMM_TEX, ink, paper, 0.6))
	_kit_face("BldgGraff", BLDG_K, 168.2, 3.05, 10.2, 0.15, true, _kit_mat(COMM_TEX, ink, paper, 0.75))
	# South side of the canyon. The face toward the street is the north face.
	_kit_face("South0", BLDG_A, 132.0, 16.2, 9.2, PI, false, _kit_mat(COMM_TEX, ink, paper, 0.7))
	_kit_face("South1", BLDG_E, 141.8, 16.5, 12.4, PI, false, _kit_mat(COMM_TEX, ink, cool, 0.65))
	_kit_face("South2", BLDG_C, 151.0, 16.1, 8.0, PI, false, _kit_mat(COMM_TEX, ink, paper, 0.6))
	_kit_face("South3", BLDG_SKY_A, 160.8, 16.6, 16.5, PI, false, _kit_mat(COMM_TEX, ink, cool, 0.55))
	_kit_face("South4", BLDG_G, 170.2, 16.3, 11.0, PI + 0.08, false, _kit_mat(COMM_TEX, ink, paper, 0.7))
	# A tall kit tower closes the east end of the view.
	_kit_stand("BlockEnd", BLDG_SKY_C, Vector3(184.0, 0.0, 12.0), PI * 0.5, 22.0, _kit_mat(COMM_TEX, ink, cool, 0.1))
	_bill(self, "GraffPatch", Vector3(167.6, 2.4, 3.05), Vector2(2.4, 1.35), GRAFF, 0.0, false)
	for i in 4:
		var stain := _decal("FacadeGrime%d" % i, GRIME, Vector3(132.0 + i * 9.0, 1.3, 3.2), Vector2(1.4, 1.6))
		stain.rotation.y = 0.0

## Ground floor of Lumen & Linen. Door 2.1 m. The fascia image is the sign.
func _storefront() -> void:
	var door_y := WALK_Y + DOOR_H * 0.5
	var door := Blocks.visual(self, "ShopDoor", Vector3(137.05, door_y, 2.72), Vector3(1.02, DOOR_H, 0.08), Color("1a120e"))
	door.material_override = _flat(Color("140e0c"), 0.0)
	var frame := Blocks.visual(self, "DoorFrame", Vector3(137.05, door_y, 2.64), Vector3(1.22, DOOR_H + 0.12, 0.06), Color("e10600"))
	frame.material_override = _flat(Color("e10600"), 0.25)
	var lintel := Blocks.visual(self, "DoorLintel", Vector3(137.05, WALK_Y + DOOR_H + 0.08, 2.7), Vector3(1.4, 0.08, 0.1), Color("e2ff3d"))
	lintel.material_override = _flat(Color("e2ff3d"), 0.4)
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
	var awning := Blocks.visual(self, "BoutiqueAwning", Vector3(143.4, WALK_Y + 3.95, 3.15), Vector3(8.8, 0.08, 1.2), Color("e2ff3d"))
	awning.material_override = _flat(Color("e2ff3d"), 0.35)
	_omni("StoreGlow", Vector3(143.4, WALK_Y + 3.3, 4.6), Color("e2ff3d"), 1.4, 8.0)
	_bill(self, "ShutterBay", Vector3(160.8, WALK_Y + 1.45, 2.5), Vector2(3.4, 2.6), SHUTTER, 0.0, false)
	_car("ParkedC", Vector3(136.8, 0.0, 11.0), 0.35, Color("e07a62"), "sedan")

func _shop_window(node_name: String, at: Vector3) -> void:
	var glass := Blocks.visual(self, node_name, at, Vector3(1.7, 1.45, 0.04), Color("241c16"))
	glass.material_override = _flat(Color("ffd2a4"), 0.55)
	Blocks.visual(self, node_name + "Curtain", at + Vector3(-0.45, 0.05, 0.03), Vector3(0.45, 1.2, 0.02), Color("efe8dc"))
	var top := Blocks.visual(self, node_name + "Top", at + Vector3(0, 0.78, 0.05), Vector3(1.9, 0.08, 0.08), Color("e2ff3d"))
	top.material_override = _flat(Color("e2ff3d"), 0.35)
	var bot := Blocks.visual(self, node_name + "Bot", at + Vector3(0, -0.78, 0.05), Vector3(1.9, 0.08, 0.08), Color("e10600"))
	bot.material_override = _flat(Color("e10600"), 0.2)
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
	line.modulate = Color("e2ff3d")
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


func _kit_mat(tex: Texture2D, dark: Color, light: Color, grime := 0.4, glow := 0.0, use_tex := 1.0, halo := 0.28) -> ShaderMaterial:
	var key := "%s|%s|%s|%.2f|%.2f|%.0f|%.2f" % [tex.resource_path, dark.to_html(false), light.to_html(false), grime, glow, use_tex, halo]
	if _kit_mats.has(key):
		return _kit_mats[key]
	var mat := ShaderMaterial.new()
	mat.shader = KIT_SHADER
	mat.set_shader_parameter("kit_tex", tex)
	mat.set_shader_parameter("color_dark", dark)
	mat.set_shader_parameter("color_light", light)
	mat.set_shader_parameter("grime", grime)
	mat.set_shader_parameter("halftone", halo)
	mat.set_shader_parameter("use_tex", use_tex)
	if glow > 0.0:
		mat.set_shader_parameter("emission_color", light)
		mat.set_shader_parameter("emission_energy", glow)
	_kit_mats[key] = mat
	return mat

func _paint_kit(n: Node, mat: Material) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children():
		_paint_kit(c, mat)

func _local_aabb(n: Node3D) -> AABB:
	var out := AABB()
	var first := true
	var stack: Array[Node] = [n]
	while stack.size() > 0:
		var node: Node = stack.pop_back()
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			var xf := n.global_transform.affine_inverse() * mi.global_transform
			var bb: AABB = xf * mi.get_aabb()
			out = bb if first else out.merge(bb)
			first = false
		for c in node.get_children():
			stack.append(c)
	return out

func _world_aabb(n: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for c in n.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		var bb: AABB = mi.global_transform * mi.get_aabb()
		out = bb if first else out.merge(bb)
		first = false
	if n is MeshInstance3D:
		var self_bb: AABB = (n as MeshInstance3D).global_transform * (n as MeshInstance3D).get_aabb()
		out = self_bb if first else out.merge(self_bb)
	return out

func _kit_spawn(scene: PackedScene, node_name: String, mat: Material) -> Node3D:
	var n := scene.instantiate() as Node3D
	n.name = node_name
	add_child(n)
	_paint_kit(n, mat)
	return n

## axis 0/1/2 picks which local size becomes `target`. The mesh then sits with its feet on at.y.
func _kit_stand(node_name: String, scene: PackedScene, at: Vector3, yaw: float, target: float, mat: Material, axis := 1) -> Node3D:
	var n := _kit_spawn(scene, node_name, mat)
	n.scale = Vector3.ONE
	n.rotation = Vector3.ZERO
	var bb := _local_aabb(n)
	var dim := bb.size.y
	if axis == 0:
		dim = bb.size.x
	elif axis == 2:
		dim = bb.size.z
	n.scale = Vector3.ONE * (target / maxf(dim, 0.001))
	n.rotation.y = yaw
	var world := _world_aabb(n)
	n.global_position += Vector3(at.x - world.get_center().x, at.y - world.position.y, at.z - world.get_center().z)
	return n

## North buildings face +Z. South buildings (yaw around PI) face -Z. `front_max_z` picks which side meets face_z.
func _kit_face(node_name: String, scene: PackedScene, x: float, face_z: float, height: float, yaw: float, front_max_z: bool, mat: Material) -> Node3D:
	var n := _kit_stand(node_name, scene, Vector3(x, 0.0, face_z), yaw, height, mat, 1)
	var world := _world_aabb(n)
	var face: float = (world.position.z + world.size.z) if front_max_z else world.position.z
	n.global_position += Vector3(0.0, 0.0, face_z - face)
	return n

func _kit_instances(node_name: String, scene: PackedScene, xforms: Array[Transform3D], mat: Material) -> void:
	if xforms.is_empty():
		return
	var src := scene.instantiate()
	var mis := src.find_children("*", "MeshInstance3D", true, false)
	if mis.is_empty():
		src.free()
		return
	var mesh: Mesh = (mis[0] as MeshInstance3D).mesh
	src.free()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)

func _car(node_name: String, at: Vector3, yaw: float, color: Color, kind := "sedan") -> void:
	var scene: PackedScene = CAR_SEDAN
	var length := 4.2
	var fin := Color("e2ff3d")
	var hover := 0.86
	if kind == "hatch":
		scene = CAR_HATCH
		length = 3.75
		fin = Color("e10600")
	elif kind == "van":
		scene = CAR_VAN
		length = 4.5
		fin = Color("e8e6e2")
	elif kind == "truck":
		scene = CAR_TRUCK
		length = 6.6
		fin = Color("e10600")
		hover = 1.05
	_hover_model(node_name, scene, at, yaw, color, fin, length, hover)

## Kenney car body, wheels hidden, floating on glowing pads. Length of the model is local Z; yaw + 90° lays it along the street.
func _hover_model(node_name: String, scene: PackedScene, at: Vector3, yaw: float, paint: Color, fin: Color, length: float, hover: float) -> void:
	var n := Node3D.new()
	n.name = node_name
	n.position = at
	n.rotation.y = yaw + PI * 0.5
	n.add_to_group("hover_bob")
	n.set_meta("bob_phase", at.x * 0.37)
	n.set_meta("hover_base", hover)
	add_child(n)
	var model := scene.instantiate() as Node3D
	model.name = "Body"
	model.position.y = hover
	n.add_child(model)
	var shell := _kit_mat(CAR_TEX, paint.darkened(0.55), paint, 0.04, 0.0, 1.0, 0.07)
	_hide_wheels(model, shell)
	var bb := _mesh_aabb(model)
	var longest := maxf(bb.size.x, bb.size.z)
	if longest < 0.05:
		longest = 2.5
	var s := length / longest
	model.scale = Vector3.ONE * s
	var rear_z := bb.position.z - bb.size.z * 0.46
	_box(model, "Fin", Vector3(0.0, bb.size.y * 0.95, rear_z), Vector3(0.04, bb.size.y * 0.55, 0.1), _flat(fin, 0.45))
	var pad := _flat(Color("e8ff9a"), 1.7)
	for along in [-1.0, 1.0]:
		_box(model, "Pad", Vector3(0.0, 0.12, bb.position.z + along * bb.size.z * 0.08), Vector3(bb.size.x * 0.22, 0.025, bb.size.z * 0.08), pad)
	var glow := MeshInstance3D.new()
	glow.name = "HoverGlow"
	var gq := QuadMesh.new()
	gq.size = Vector2(bb.size.x * 0.7, bb.size.z * 0.55)
	glow.mesh = gq
	glow.rotation.x = -PI * 0.5
	glow.position = Vector3(bb.position.x, 0.0, bb.position.z)
	var gm := StandardMaterial3D.new()
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.albedo_color = Color(0.91, 1.0, 0.62, 0.42)
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.emission_enabled = true
	gm.emission = Color("e8ff9a")
	gm.emission_energy_multiplier = 0.8
	gm.cull_mode = BaseMaterial3D.CULL_DISABLED
	glow.material_override = gm
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model.add_child(glow)
	var shadow := MeshInstance3D.new()
	shadow.name = "HoverShadow"
	var q := QuadMesh.new()
	q.size = Vector2(bb.size.x * s * 1.05, length * 0.88)
	shadow.mesh = q
	shadow.rotation.x = -PI * 0.5
	shadow.position = Vector3(0.0, 0.03, 0.0)
	var sm := StandardMaterial3D.new()
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.albedo_color = Color(0.0, 0.0, 0.0, 0.38)
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.cull_mode = BaseMaterial3D.CULL_DISABLED
	shadow.material_override = sm
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(shadow)

func _hide_wheels(n: Node, mat: Material) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if "wheel" in mi.name.to_lower():
			mi.visible = false
		else:
			mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children():
		_hide_wheels(c, mat)

func _mesh_aabb(root: Node3D) -> AABB:
	var box := AABB()
	var has := false
	var stack: Array[Node] = [root]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if not (n is MeshInstance3D):
			continue
		var mi := n as MeshInstance3D
		if not mi.visible or mi.mesh == null:
			continue
		var local := root.global_transform.affine_inverse() * mi.global_transform
		var piece := local * mi.mesh.get_aabb()
		if not has:
			box = piece
			has = true
		else:
			box = box.merge(piece)
	return box

func _paint_metal(paint: Color) -> ShaderMaterial:
	return _kit_mat(COMM_TEX, paint.darkened(0.18), paint, 0.02, 0.0, 0.0, 0.05)

func _box(parent: Node, node_name: String, at: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.position = at
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func _streetlight(node_name: String, at: Vector3) -> void:
	var mat := _kit_mat(ROAD_TEX, Color("141416"), Color("d8d4c8"), 0.12, 0.0)
	_kit_stand(node_name, PROP_LAMP, at, 0.0, 5.4, mat, 1)
	var light := OmniLight3D.new()
	light.name = node_name + "Light"
	light.position = at + Vector3(0.0, 4.7, 0.35)
	light.light_color = Color("e2ff3d")
	light.light_energy = 1.7
	light.omni_range = 14.0
	add_child(light)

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

func _grade_ground(body: Node, albedo: Color, mix_amt: float) -> void:
	var mi: MeshInstance3D = body as MeshInstance3D
	if mi == null:
		for ch in body.get_children():
			if ch is MeshInstance3D:
				mi = ch
				break
	if mi == null or not (mi.material_override is ShaderMaterial):
		return
	var mat := mi.material_override as ShaderMaterial
	mat.set_shader_parameter("albedo", albedo)
	mat.set_shader_parameter("texture_mix", mix_amt)

func _hide_meshes(body: Node) -> void:
	for ch in body.get_children():
		if ch is MeshInstance3D:
			(ch as MeshInstance3D).visible = false

## Kit buildings stand in for the alley slabs. Feet on the lane, fronts toward the lane, depth outside it.
func _alley_fronts() -> void:
	var mat := _kit_mat(COMM_TEX, Color("121214"), Color("f4f0e6"), 0.75)
	var north: Array[PackedScene] = [BLDG_A, BLDG_C, BLDG_E, BLDG_G, BLDG_I]
	var heights: Array[float] = [8.2, 10.4, 7.6, 9.4, 11.2]
	for i in north.size():
		_kit_face("AlleyN%d" % i, north[i], 87.5 + float(i) * 8.2, 22.45, heights[i], 0.0, true, mat)
	var south: Array[PackedScene] = [BLDG_K, BLDG_E, BLDG_A, BLDG_C]
	for i in south.size():
		_kit_face("AlleyS%d" % i, south[i], 88.0 + float(i) * 9.5, 35.75, heights[i], PI, false, mat)

func _omni(node_name: String, at: Vector3, color: Color, energy: float, radius: float) -> void:
	var l := OmniLight3D.new()
	l.name = node_name
	l.position = at
	l.light_color = color
	l.light_energy = energy
	l.omni_range = radius
	add_child(l)

## Painted cab, cargo and wheels on the existing van box. The box collision stays the lane block.
## The delivery model sits in the lane. The box collision stays the lane block, and Cab stays for the test.
func _van_shape(body: Node3D) -> void:
	var plain: Array = []
	for child in body.get_children():
		if child is MeshInstance3D:
			plain.append(child)
	for child in plain:
		(child as MeshInstance3D).visible = false
	var cab := Node3D.new()
	cab.name = "Cab"
	body.add_child(cab)
	_car("BoxTruck", Vector3(112.0, 0.0, 29.0), 0.0, Color("f3efe4"), "truck")

func _furniture() -> void:
	# CC0 street props along the curb. Cones share one mesh.
	var cone_mat := _kit_mat(ROAD_TEX, Color("1a1a1c"), Color("e10600"), 0.05)
	var barrier_mat := _kit_mat(ROAD_TEX, Color("1a1a1c"), Color("e8e2d4"), 0.2)
	var cone_xf: Array[Transform3D] = []
	for i in 8:
		var s := 0.72 / 0.09
		var basis := Basis(Vector3.UP, float(i) * 0.4).scaled(Vector3.ONE * s)
		cone_xf.append(Transform3D(basis, Vector3(138.5 + i * 4.6, 0.0, 7.35)))
	_kit_instances("CurbCones", PROP_CONE, cone_xf, cone_mat)
	_kit_stand("NewsBox", PROP_BARRIER, Vector3(144.2, 0.0, 6.35), 0.2, 0.85, barrier_mat, 1)
	_kit_stand("Bench", PROP_BENCH, Vector3(151.5, 0.0, 5.7), PI * 0.5, 0.85, _kit_mat(COMM_TEX, Color("121214"), Color("f4f0e6"), 0.1), 1)
	var signal_mat := _kit_mat(ROAD_TEX, Color("141416"), Color("e8e2d4"), 0.1, 0.15)
	_kit_stand("Signal", PROP_SIGNAL, Vector3(168.5, 0.0, 6.4), PI, 3.2, signal_mat, 1)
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
	var bulb := Blocks.visual(self, "BackDoorBulb", Vector3(102.0, 2.55, 22.55), Vector3(0.16, 0.1, 0.16), Color("e2ff3d"))
	bulb.material_override = _flat(Color("e2ff3d"), 1.6)
	_omni("BackDoorLight", Vector3(102.0, 2.3, 23.4), Color("e2ff3d"), 1.1, 7.0)
	_omni("AlleyCool", Vector3(112.0, 4.2, 31.5), Color("e8e6e2"), 0.18, 10.0)
	_bill(self, "AlleyGraffN", Vector3(108.5, 2.6, 22.16), Vector2(2.2, 1.3), GRAFF, 0.0, false)
	_bill(self, "AlleyGraffS", Vector3(96.0, 3.2, 35.95), Vector2(1.8, 1.1), GRAFF, PI, false)
	# Extra dumpster and trash, visual, against the walls.
	var alley_mat := _kit_mat(ROAD_TEX, Color("121214"), Color("f4f0e6"), 0.16)
	_kit_stand("DumpsterB", PROP_DUMPSTER, Vector3(120.5, 0.0, 34.2), 0.4, 1.35, alley_mat, 1)
	_kit_stand("AlleyPole", PROP_POLE, Vector3(92.0, 0.0, 26.5), 0.0, 6.5, _kit_mat(ROAD_TEX, Color("121214"), Color("d8d6d2"), 0.1), 1)
	_kit_stand("AlleyWires", PROP_WIRES, Vector3(108.0, 6.4, 29.0), 0.0, 8.0, _kit_mat(ROAD_TEX, Color("111114"), Color("2a2a2c"), 0.0), 0)
	_kit_stand("AlleyBarrier", PROP_BARRIER, Vector3(99.2, 0.0, 33.6), 0.6, 0.9, _kit_mat(ROAD_TEX, Color("121214"), Color("e2ff3d"), 0.05), 1)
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
	for child in body.get_children():
		if child is MeshInstance3D or child is Sprite3D:
			(child as Node3D).visible = false
	_kit_stand("DumpsterModel", PROP_DUMPSTER, Vector3(96.5, 0.0, 23.2), 0.15, 1.45, _kit_mat(ROAD_TEX, Color("121214"), Color("f4f0e6"), 0.16), 1)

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
