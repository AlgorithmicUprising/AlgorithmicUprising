extends RefCounted
## V2, the part that does not pick a side on the chest patch versus the ZR-0 plate.
## The doorway uses the existing P.4 puppet. The phone shows that puppet's deadpan face once he has a name.

const Act1 = preload("res://scripts/story/act1.gd")
const Hud = preload("res://scripts/story/story_hud.gd")

var t: Node

func run(host: Node) -> void:
	t = host
	var root := Node3D.new()
	t.add_child(root)
	var act := Act1.new()
	act.root = root
	act._zero_door()
	var z = root.get_node_or_null("ZeroAtDoor")
	t.expect(z != null and z.current == "awake" and z.visible, "doorway: the P.4 puppet is awake where the block stood")
	t.expect("ZR-0" in z.back_plate.text and z.back_plate.get_parent() == z.head, "doorway: the back plate is untouched")
	t.expect(z.get_node_or_null("ServoArmL/Elbow/Hand") != null and z.get_node_or_null("Jacket/BodyBack") != null, "doorway: painted arm layers and a jacket back")
	t.expect(z.find_child("Screen", true, false) != null and not z.chest_patch.visible, "doorway: the CRT screen is his, and the chest patch is off")
	var hud := Hud.new()
	t.add_child(hud)
	await t.get_tree().process_frame
	hud.phone_header("???", "via YARD-PUBLIC (no internet)")
	t.expect(hud.phone_sender == "???" and not hud.phone_face.visible and hud.phone_avatar.visible, "phone: before P.4 the header is still ???")
	hud.phone_header("ZERO", "")
	t.expect(hud.phone_face.visible and str(hud.phone_face.texture.resource_path) == str(z.face.texture.resource_path) and not hud.phone_avatar.visible, "phone: ZERO uses the puppet's deadpan face")
	var actor: Node = load("res://scripts/zero_actor.gd").new()
	t.add_child(actor)
	var puppet: Node = actor.get("rig")
	var mark: Node = puppet.get("chest_patch")
	t.expect(mark != null and not mark.visible, "HQ: the room uses this cutout, patch off")
	puppet.call("drive", 0.1, true)
	t.expect(str(puppet.get("pose_name")) == "talk" and actor.find_child("Screen", true, false) != null, "HQ: talking raises a pose on the same CRT")
	actor.queue_free()
	var p4 := FileAccess.get_file_as_string("res://data/missions/prologue_cinematics.json")
	t.expect("Servos whine" not in p4 and "shrugs the leather" not in p4 and "Hi. I'm Zero." in p4, "P.4: Zero's actions are shown, and the spoken line stays")
	root.queue_free()
	hud.queue_free()
