extends RefCounted
## V1: the cutout rig, and Nana Ines as a marked placeholder that only uses the script (seventy, a toolbelt).

const Kit = preload("res://scripts/story/act1_kit.gd")

var t: Node

func run(host: Node) -> void:
	t = host
	var root := Node3D.new()
	t.add_child(root)
	var nana := Kit.nana(root, "NanaInes", Vector3(292.5, 0.0, -17.8))
	t.expect(nana.name == "NanaInes", "nana: the node keeps the name the scenes look up")
	t.expect(nana.position.distance_to(Vector3(292.5, 0.0, -17.8)) < 0.01, "nana: she stands where the community center drop put the block")
	t.expect(bool(nana.get_meta("placeholder")) and bool(nana.get_meta("cutout")), "nana: a cutout, marked placeholder")
	t.expect("seventy" in str(nana.get_meta("canon")) and "toolbelt" in str(nana.get_meta("canon")), "nana: the note is the script, not a new biography")
	t.expect(bool(nana.get_meta("toolbelt")), "nana: the toolbelt is on the spec")
	var stamp := nana.get_node_or_null("PlaceholderStamp") as Label3D
	t.expect(stamp != null and stamp.text == "PLACEHOLDER", "nana: the card is stamped PLACEHOLDER")
	var card := nana.get_node_or_null("Card") as Sprite3D
	t.expect(card != null and card.billboard == BaseMaterial3D.BILLBOARD_FIXED_Y and not card.shaded, "nana: a flat unshaded card, like Fony and Zero")
	var img := card.texture.get_image()
	var belt := img.get_pixel(32, img.get_height() - 1 - 48)
	var face := img.get_pixel(32, img.get_height() - 1 - 100)
	t.expect(belt.r < 0.25 and face.a > 0.9 and absf(face.r - face.g) < 0.08, "nana: a dark toolbelt and a blank head (no drawn eyes)")
	t.expect(absf(nana.height - 1.62) < 0.01, "nana: the stand-in height stays 1.62")
	root.queue_free()
