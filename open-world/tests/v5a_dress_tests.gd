extends RefCounted
## V5a: Glass Row and the dark arcade read as places. Shoppers stay unmarked capsules.

const P3 = preload("res://scripts/story/p3_power_on.gd")

var t: Node

func run(host: Node) -> void:
	t = host
	var row: Node3D = load("res://districts/glass_row_edge/glass_row_edge.tscn").instantiate()
	t.add_child(row)
	var shop := row.get_node("Shopper0")
	t.expect(shop.get_node("Body").mesh is CapsuleMesh, "P.2: shoppers stay capsules")
	var stamp := shop.get_node("PlaceholderStamp") as Label3D
	t.expect(bool(shop.get_meta("placeholder")) and stamp.text == "PLACEHOLDER", "P.2: unnamed shoppers are marked PLACEHOLDER")
	var kiosk := row.get_node("MisterKiosk")
	t.expect(kiosk.get_node_or_null("Mist") != null and kiosk.get_node_or_null("Base") != null and kiosk.get_node_or_null("Nozzle") != null, "P.2: the mister kiosk has a base, a nozzle and the mist")
	var tag := kiosk.get_node("KioskTag") as Label3D
	t.expect(tag.text.begins_with("COMFORT MIST"), "P.2: the kiosk keeps the Silver-tier line")
	var screen := row.get_node("ScreenMeter")
	t.expect(screen.get_node_or_null("Face") != null and screen.get_node_or_null("Ad") != null, "P.2: the street screens still have an ad and a face")
	t.expect(screen.get_node("Face/ZeroFace").texture != null, "P.2: Zero's face on a screen is the shipped deadpan")
	t.expect(row.get_node_or_null("DeliveryVan/Cab") != null and row.get_node_or_null("DrainGrate/Mouth") != null and row.get_node_or_null("BoutiqueAwning") != null, "P.2: the van, the grate mouth and the storefront awning stay")
	row.queue_free()
	var room: Node3D = load("res://districts/solar_arcade_dark/solar_arcade_dark.tscn").instantiate()
	t.add_child(room)
	t.expect(room.get_node_or_null("Cabinet0/Cloth") != null and room.get_node_or_null("Cabinet0/ClothSide") != null, "P.3: a cabinet wears a sheet with a hanging side")
	t.expect(room.get_node_or_null("ToppledCabinet/CabinetShell") != null, "P.3: the climb is still the fallen cabinet")
	var fuse := room.get_node("FuseCoinBox") as MeshInstance3D
	t.expect(fuse.mesh is CylinderMesh and fuse.get_node_or_null("Cap") != null, "P.3: a fuse is a tube, not a gold cube")
	var warning := room.get_node("BreakerLabel") as Label3D
	t.expect(warning.text.contains("IT TALKS"), "P.3: the breaker warning is unchanged")
	room.queue_free()
	var beam := P3.sweep_beam()
	var mat := beam.material_override as StandardMaterial3D
	t.expect(beam.name == "Beam" and beam.mesh is BoxMesh and (beam.mesh as BoxMesh).size.z > 4.0 and mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA, "P.3: the sweep is a visible shaft into the room")
