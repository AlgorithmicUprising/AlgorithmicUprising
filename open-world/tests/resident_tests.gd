extends RefCounted
## Approved Act I residents (Nov 30 2026). No PLACEHOLDER stamp. Bailey's cabinet is 1.9 m.

const Kit = preload("res://scripts/story/act1_kit.gd")
const Hud = preload("res://scripts/story/story_hud.gd")

var t: Node

func run(host: Node) -> void:
	t = host
	var root := Node3D.new()
	t.add_child(root)
	var files := [
		["nana_ines_volt_front.png", 1.62],
		["mr_delacroix_pose_bench_towel.png", 1.094],
		["biscuit_pose_panting.png", 0.299],
		["biscuit_pose_wheelbarrow.png", 0.621],
		["mrs_okonkwo_pose_doorway_baby.png", 1.732],
		["kid_on_the_stairs_pose_stairs_pointing.png", 1.049],
		["rooftop_gardener_pose_ice_by_tomatoes.png", 1.331],
		["little_girl_pose_looking_up.png", 1.047],
		["teen_skater_a_front.png", 1.6],
		["teen_skater_b_front.png", 1.549],
		["teen_skaters_pose_hyped.png", 1.758],
		["free_clinic_woman_pose_cool_cloth.png", 1.403],
		["neighbor_flats_front.png", 1.7],
		["bailey_front.png", 1.9],
	]
	for row in files:
		var who := Kit.approved(root, "R", str(row[0]), float(row[1]), Vector3.ZERO)
		var card := who.get_node("Card") as Sprite3D
		t.expect(card.texture != null, "resident art loads: %s" % str(row[0]))
		t.expect(who.get_node_or_null("PlaceholderStamp") == null, "no stamp: %s" % str(row[0]))
		t.expect(is_equal_approx(card.pixel_size, float(row[1]) / float(card.texture.get_height())), "scale: %s" % str(row[0]))
		t.expect(is_equal_approx(card.position.y, float(row[1]) * 0.5), "feet on the ground: %s" % str(row[0]))
		who.queue_free()
	var swapped := Kit.approved(root, "N2", "neighbor_flats_front.png", 1.7, Vector3.ZERO, 0.0, "", Color(0.62, 0.74, 1.0, 1))
	t.expect(swapped.get_node("Card").modulate.b > swapped.get_node("Card").modulate.r, "second neighbor is a colour swap of the same sheet")
	swapped.queue_free()
	var room := load("res://districts/solar_arcade_dark/solar_arcade_dark.tscn").instantiate() as Node3D
	t.add_child(room)
	var cab := room.get_node("BaileyCabinet") as StaticBody3D
	var mesh: BoxMesh = null
	for ch in cab.get_children():
		if ch is MeshInstance3D:
			mesh = (ch as MeshInstance3D).mesh as BoxMesh
	t.expect(mesh != null and is_equal_approx(mesh.size.y, 1.9), "Bailey's cabinet is 1.9 m, not the 2.5 m stand-in")
	var face := room.get_node("BaileyFace") as Sprite3D
	t.expect(face.texture != null, "Bailey starts on the apologetic screen")
	t.expect(is_equal_approx(face.pixel_size, 0.44 / 368.0), "Bailey's screen face is sized to the CRT")
	t.expect(face.position.z > -13.0, "Bailey's face sits behind the dust sheet until the sheet comes off")
	face.texture = Kit.resident_tex("bailey_screen_face_delighted.png")
	t.expect(face.texture != null, "Bailey's screen face swaps")
	t.expect(room.get_node("BaileySign").text == "GRIND THE TERMS", "the cabinet keeps its name")
	room.queue_free()
	var flats := load("res://districts/stillwater_flats/stillwater_flats.tscn").instantiate() as Node3D
	t.add_child(flats)
	for who_name in ["NanaInes", "MrDelacroix", "Biscuit", "MrsOkonkwo", "KidOnStairs", "RooftopGardener"]:
		var who := flats.get_node(who_name) as Node3D
		t.expect(who.get_node_or_null("PlaceholderStamp") == null and not bool(who.get_meta("placeholder")), "Stillwater: %s is an approved cutout" % who_name)
		t.expect((who.get_node("Card") as Sprite3D).texture != null, "Stillwater: %s art loads" % who_name)
	t.expect(str(flats.get_node("NanaInes").get_meta("resident_file")) == "nana_ines_volt_pose_wiring_fan.png", "Nana is wiring the fan outside the community center")
	t.expect(str(flats.get_node("Biscuit").get_meta("resident_file")) == "biscuit_pose_panting.png", "Biscuit is down by the bench")
	t.expect(flats.get_node("KidOnStairs").position.y == 0.0, "the kid's painted stairs sit on the ground")
	flats.queue_free()
	var hud := Hud.new()
	t.add_child(hud)
	await t.get_tree().process_frame
	for speaker in ["NANA INES", "MR. DELACROIX", "MRS. OKONKWO", "KID ON STAIRS", "ROOFTOP GARDENER", "TEEN SKATER", "NEIGHBOR", "FREE CLINIC", "LITTLE GIRL", "BAILEY"]:
		hud.say(speaker, "Hello.")
		t.expect(hud.talk_portrait.visible and hud.talk_portrait.texture != null, "dialogue close-up: %s" % speaker)
	hud.queue_free()
	root.queue_free()
