extends RefCounted
## V1: the cutout rig. Nana Ines is the approved sheet (Nov 30 2026), no PLACEHOLDER stamp.

const Kit = preload("res://scripts/story/act1_kit.gd")

var t: Node

func run(host: Node) -> void:
	t = host
	var root := Node3D.new()
	t.add_child(root)
	var nana := Kit.nana(root, "NanaInes", Vector3(292.5, 0.0, -17.8))
	t.expect(nana.name == "NanaInes", "nana: the node keeps the name the scenes look up")
	t.expect(nana.position.distance_to(Vector3(292.5, 0.0, -17.8)) < 0.01, "nana: she stands where the community center drop put the block")
	t.expect(bool(nana.get_meta("cutout")) and not bool(nana.get_meta("placeholder")), "nana: the approved sheet, no placeholder stamp")
	t.expect(nana.get_node_or_null("PlaceholderStamp") == null, "nana: the PLACEHOLDER stamp is gone")
	var card := nana.get_node_or_null("Card") as Sprite3D
	t.expect(card != null and card.texture != null and card.billboard == BaseMaterial3D.BILLBOARD_FIXED_Y and not card.shaded, "nana: a flat unshaded card")
	t.expect(is_equal_approx(card.pixel_size, 1.62 / float(card.texture.get_height())), "nana: pixel size is her height over the image")
	root.queue_free()
