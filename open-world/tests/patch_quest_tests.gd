extends RefCounted
## The ? patch is a gift. Zero starts without it. The flag puts it on the cutout and the rig.

const Puppet = preload("res://scripts/story/zero_puppet.gd")
const Rig = preload("res://scripts/zero_rig.gd")
const JsonFile = preload("res://scripts/json_file.gd")
const Hud = preload("res://scripts/story/story_hud.gd")
const GIFT := "PLACEHOLDER. On the chest, then. (beat) It is a gift. I will wear it."

var t: Node

func run(host: Node) -> void:
	t = host
	var body_img: Image = (load("res://assets/zero_puppet/zero_body.png") as Texture2D).get_image()
	var leather: Color = body_img.get_pixel(220, 130)
	t.expect(leather.r < 0.25, "body: the starting jacket has no red ? at the old patch (r %.2f)" % leather.r)
	var patch_img: Image = (load("res://assets/zero_puppet/zero_patch.png") as Texture2D).get_image()
	var red: Color = patch_img.get_pixel(220, 130)
	t.expect(red.a > 0.5 and red.r > 0.4 and red.r > red.g, "overlay: the ? patch art is still the red mark")
	var z := Puppet.new()
	t.add_child(z)
	t.expect(z.chest_patch != null and not z.chest_patch.visible, "puppet: the chest patch starts hidden")
	t.expect("ZR-0" in z.back_plate.text, "puppet: the ZR-0 plate is still on the back")
	z.set_patch(true)
	t.expect(z.chest_patch.visible, "puppet: the flag shows the patch")
	z.queue_free()
	var rig := Rig.new()
	t.add_child(rig)
	var box := rig.chest.get_node_or_null("QuestionPatch") as Node3D
	var mark := rig.chest.get_node_or_null("QuestionMark") as Node3D
	t.expect(box != null and not box.visible and mark != null and not mark.visible, "rig: the free-roam chest mark starts off")
	rig.wear_patch(true)
	t.expect(box.visible and mark.visible, "rig: wear_patch turns the mark on")
	rig.queue_free()
	var doc = JsonFile.read("res://data/missions/act1_scenes.json")
	var raw := JSON.stringify(doc)
	t.expect("gift_patch" in raw and "zero_chest_patch" in raw, "1.1: the gift is a step on Fine Print")
	t.expect("PLACEHOLDER. This was in the junk." in raw and "PLACEHOLDER. A question mark." in raw, "1.1: the exchange is marked PLACEHOLDER")
	t.expect("first thing anyone" not in raw, "1.1: the gift does not add a new biography")
	await _dialogue_prompts()

func _dialogue_prompts() -> void:
	var hud := Hud.new()
	t.add_child(hud)
	await t.get_tree().process_frame
	var look := Label.new()
	look.text = "Click to look"
	look.set_anchors_preset(Control.PRESET_CENTER)
	look.offset_left = -220
	look.offset_right = 220
	look.offset_top = -40
	look.offset_bottom = 40
	look.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_child(look)
	var sizes: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900), Vector2i(1920, 1080)]
	for size in sizes:
		t.get_window().size = size
		await t.get_tree().process_frame
		hud.prompt("E  talk to Zero")
		hud.hush()
		t.expect(hud.prompt_panel.visible and "talk to Zero" in hud.prompt_label.text, "prompt: E talk to Zero shows before the gift line (%s)" % size)
		hud.say("ZERO", GIFT)
		await t.get_tree().process_frame
		look.visible = not hud.dialogue_open()
		t.expect(hud.dialogue_open() and not hud.prompt_panel.visible and not look.visible, "dialogue: the gift line hides E talk to Zero and Click to look (%s)" % size)
		var talk := hud.talk_panel.get_global_rect()
		t.expect(not hud.prompt_panel.visible or not talk.intersects(hud.prompt_panel.get_global_rect()), "dialogue: no visible E prompt on the gift box (%s)" % size)
		t.expect(not look.visible or not talk.intersects(look.get_global_rect()), "dialogue: no visible Click to look on the gift box (%s)" % size)
		t.expect(hud.talk_label.text == GIFT, "dialogue: the gift line is unchanged (%s)" % size)
		hud.hush()
		t.expect(hud.prompt_panel.visible and "talk to Zero" in hud.prompt_label.text, "dialogue: E talk to Zero comes back when the line ends (%s)" % size)
	hud.queue_free()
