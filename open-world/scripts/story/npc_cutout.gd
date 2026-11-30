extends Node3D
## A painted 2D cutout, the same kind of card as zero_puppet.gd (a Sprite3D, unshaded, alpha cut).
## The picture is drawn in code from a spec. A placeholder spec stamps PLACEHOLDER and does not invent a face.
## Nana Ines is the only named card: the script says she is seventy and wears a toolbelt. No approved sheet.

var card: Sprite3D
var height := 1.7

func build(spec: Dictionary) -> void:
	height = float(spec.get("height", 1.7))
	var body := spec.get("body", Color("e6e0d0")) as Color
	var toolbelt := bool(spec.get("toolbelt", false))
	var placeholder := bool(spec.get("placeholder", true))
	set_meta("cutout", true)
	set_meta("placeholder", placeholder)
	set_meta("canon", str(spec.get("canon", "")))
	set_meta("toolbelt", toolbelt)
	var img := _paint(body, toolbelt)
	var tex := ImageTexture.create_from_image(img)
	card = Sprite3D.new()
	card.name = "Card"
	card.texture = tex
	card.pixel_size = height / float(img.get_height())
	card.centered = true
	card.position = Vector3(0, height * 0.5, 0)
	card.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	card.shaded = false
	card.double_sided = true
	card.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	card.alpha_scissor_threshold = 0.4
	card.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(card)
	if placeholder:
		var stamp := Label3D.new()
		stamp.name = "PlaceholderStamp"
		stamp.text = "PLACEHOLDER"
		stamp.position = Vector3(0, height + 0.08, 0)
		stamp.font_size = 28
		stamp.pixel_size = 0.004
		stamp.modulate = Color("d6ff4a")
		stamp.outline_size = 6
		stamp.outline_modulate = Color(0, 0, 0)
		stamp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(stamp)
	var who := str(spec.get("label", ""))
	if who != "":
		var tag := Label3D.new()
		tag.name = "Name"
		tag.text = who
		tag.position = Vector3(0, height + 0.32, 0)
		tag.font_size = 26
		tag.pixel_size = 0.009
		tag.modulate = Color("f2e8d0")
		tag.outline_size = 8
		tag.outline_modulate = Color(0.05, 0.04, 0.04)
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.visibility_range_begin = 5.0
		tag.visibility_range_begin_margin = 1.5
		tag.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		add_child(tag)

func _paint(body: Color, toolbelt: bool) -> Image:
	var img := Image.create(64, 128, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Feet on the bottom row. Legs, a plain torso, a blank head. No eyes, no hair, no clothes beyond the toolbelt.
	_box(img, 22, 0, 8, 52, body)
	_box(img, 34, 0, 8, 52, body)
	_box(img, 16, 44, 32, 44, body)
	_disc(img, 32, 100, 14, body)
	if toolbelt:
		_box(img, 16, 46, 32, 6, Color("2c2824"))
	return img

func _box(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for py in h:
		for px in w:
			img.set_pixel(x + px, (img.get_height() - 1) - (y + py), c)

func _disc(img: Image, cx: int, cy: int, r: int, c: Color) -> void:
	for py in range(cy - r, cy + r + 1):
		for px in range(cx - r, cx + r + 1):
			if Vector2(px - cx, py - cy).length() <= float(r):
				var iy := (img.get_height() - 1) - py
				if px >= 0 and py >= 0 and px < img.get_width() and iy >= 0 and iy < img.get_height():
					img.set_pixel(px, iy, c)
