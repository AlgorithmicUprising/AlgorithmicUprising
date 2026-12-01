extends RefCounted
## V5a: Glass Row and the dark arcade, painted. Shoppers are unnamed placeholder cutouts.

const P3 = preload("res://scripts/story/p3_power_on.gd")

var t: Node

func run(host: Node) -> void:
	t = host
	var row: Node3D = load("res://districts/glass_row_edge/glass_row_edge.tscn").instantiate()
	t.add_child(row)
	var shop := row.get_node("Shopper0")
	var card := shop.get_node("Card") as Sprite3D
	t.expect(card.texture != null and card.billboard == BaseMaterial3D.BILLBOARD_FIXED_Y, "P.2: shoppers are painted cutouts")
	var stamp := shop.get_node("PlaceholderStamp") as Label3D
	t.expect(bool(shop.get_meta("placeholder")) and stamp.text == "PLACEHOLDER", "P.2: unnamed shoppers are marked PLACEHOLDER")
	var kiosk := row.get_node("MisterKiosk")
	t.expect(kiosk.get_node_or_null("Mist") != null and kiosk.get_node_or_null("Base") != null and kiosk.get_node_or_null("Nozzle") != null, "P.2: the mister kiosk has a base, a nozzle and the mist")
	var tag := kiosk.get_node("KioskTag") as Label3D
	t.expect(tag.text.begins_with("COMFORT MIST"), "P.2: the kiosk keeps the Silver-tier line")
	var screen := row.get_node("ScreenMeter")
	t.expect(screen.get_node_or_null("Face") != null and screen.get_node_or_null("Ad") != null, "P.2: the street screens still have an ad and a face")
	t.expect(screen.get_node("Face/ZeroFace").texture != null, "P.2: Zero's face on a screen is the shipped deadpan")
	t.expect(row.get_node_or_null("DeliveryVan/Cab") != null and row.get_node_or_null("DrainGrate/Mouth") != null and row.get_node_or_null("LumenSign/BoutiqueFacade") != null, "P.2: the van, the grate mouth and the painted storefront stay")
	t.expect(row.get_node_or_null("AlleyPipe") != null and row.get_node_or_null("CrateA") != null and row.get_node_or_null("Dumpster/SideS") != null, "P.2: the alley has a pipe, a crate and a painted dumpster")
	t.expect(row.get_node_or_null("SkylinePlaza") != null and row.get_node_or_null("SkyAlley") != null, "P.2: a painted skyline backs the plaza and the alley")
	var door := row.get_node("ShopDoor") as MeshInstance3D
	t.expect(absf((door.mesh as BoxMesh).size.y - 2.1) < 0.05, "P.2: the shop door is 2.1 m")
	var figure := card.pixel_size * float(card.texture.get_height())
	t.expect(figure >= 1.7 and figure <= 1.8, "P.2: a shopper stands about 1.7 to 1.8 m")
	t.expect(row.get_node_or_null("Sidewalk") != null and row.get_node_or_null("Curb") != null and shop.get_node_or_null("ContactShadow") != null, "P.2: sidewalk, curb, and a contact shadow")
	row.queue_free()
	var room: Node3D = load("res://districts/solar_arcade_dark/solar_arcade_dark.tscn").instantiate()
	t.add_child(room)
	t.expect(room.get_node_or_null("Cabinet0/Cloth") != null and room.get_node_or_null("SheetArt") is Sprite3D and (room.get_node("SheetArt") as Sprite3D).texture != null, "P.3: the cloth node stays and the cabinet reads as a painted sheet")
	t.expect(room.get_node_or_null("ToppledCabinet/CabinetShell") != null, "P.3: the climb is still the fallen cabinet")
	var fuse := room.get_node("FuseCoinBox") as MeshInstance3D
	t.expect(fuse.mesh is CylinderMesh and fuse.get_node("Art") is Sprite3D, "P.3: the fuse keeps its node and wears the painted prop")
	var warning := room.get_node("BreakerLabel") as Label3D
	t.expect(warning.text.contains("IT TALKS"), "P.3: the breaker warning is unchanged")
	t.expect(room.get_node_or_null("PosterNorth") != null and room.get_node_or_null("RoomDust") is MultiMeshInstance3D and room.get_node_or_null("FloorCrate") != null, "P.3: the back wall, the dust and a crate are in the room")
	var shaft := room.get_node("LightShaft2") as MeshInstance3D
	t.expect(shaft.material_override != null and (shaft.material_override as StandardMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_ALPHA, "P.3: the roof shafts stay a haze")
	room.queue_free()
	var beam := P3.sweep_beam()
	var mat := beam.material_override as StandardMaterial3D
	t.expect(beam.name == "Beam" and beam.mesh is BoxMesh and (beam.mesh as BoxMesh).size.z > 4.0 and mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA and beam.get_node_or_null("Dust") != null, "P.3: the sweep is a visible shaft into the room, with dust")
