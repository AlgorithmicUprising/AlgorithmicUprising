extends Node3D
## Zero as a 2D cutout puppet (Act I M4, CINEMATIC P.4 first pass, Nov 20 2026), from the approved sheet's rig layers
## (assets/zero_puppet/: the body in the leather jacket, the cream CRT head, the lime glyph faces).
## He starts without the red ? on the chest. zero_patch.png is that mark, same frame as the body, shown
## only after the gift (save flag zero_chest_patch). The ZR-0 plate on the back of the CRT stays.
## Flat cards like Fony's, facing the room; the front cards are single-sided, so from behind you see the back of the
## CRT with the serial plate: "DUSK DYNAMICS · ZR-0 · PROPERTY OF" and the rest scratched out (the script has Fony
## read it in P.4). The painted body already wears the jacket. Servo arms ride at the shoulders and the shrug
## (badly, then correctly) plays on "boot". The body's back is the jacket, not a blank card.
## OPEN: P4_TITLE_SONG lives on the story host. This puppet does not play audio.
##
## stage(): "off" (hidden), "slump" (dark screen, slumped on the bench), "boot" (sitting up, loading glyph),
## "awake" (upright, deadpan face). Local +Z faces out of the screen; the owner turns the root to face the room.

const ART := "res://assets/zero_puppet/"
const PX := 0.0022
const PLATE_TEXT := "DUSK DYNAMICS · ZR-0\nPROPERTY OF ////////"
## OPEN: how long "badly, then correctly" takes. The line is the script's; this is only the pose.
const JACKET_SHRUG_S := 1.35
const LEATHER := Color("1c1e22")
const LEATHER_EDGE := Color("3a3e46")
const PAPER := Color("e8e4da")
const INK := Color("121214")
const YELLOW := Color("e2ff3d")
const SERVO := Color("6a6e76")
const HAND := Color("8d9096")

var body: Sprite3D
var chest_patch: Sprite3D
var head: Node3D
var head_card: Sprite3D
var face: Sprite3D
var back_plate: Label3D
var arm_l: Node3D
var arm_r: Node3D
var current := "off"
var shrug_t := -1.0
var pose_name := "idle"

static func deadpan_tex() -> Texture2D:
	return load(ART + "zero_face_deadpan.png")

func _ready() -> void:
	name = "ZeroPuppet"
	add_to_group("zero_puppet")
	body = _card("Body", "zero_body.png", PX)
	body.position = Vector3(0.0, 0.47, 0.0)
	chest_patch = _card("ChestPatch", "zero_patch.png", PX)
	chest_patch.position = body.position + Vector3(0.0, 0.0, 0.02)
	chest_patch.visible = false
	var jacket := Node3D.new()
	jacket.name = "Jacket"
	add_child(jacket)
	var body_back := _quad("BodyBack", Vector2(0.62, 0.9), LEATHER, jacket)
	body_back.position = Vector3(0.0, 0.48, -0.025)
	_paint(body_back, _jacket_back())
	var seam := _quad("BodySeam", Vector2(0.045, 0.62), LEATHER_EDGE)
	seam.position = Vector3(0.0, 0.5, -0.03)
	var collar := _quad("JacketCollar", Vector2(0.34, 0.08), LEATHER_EDGE, jacket)
	collar.position = Vector3(0.0, 0.82, -0.028)
	arm_l = _arm("ServoArmL", -0.3)
	arm_r = _arm("ServoArmR", 0.3)
	head = Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 0.88, 0.0)
	add_child(head)
	head_card = _card("HeadCard", "zero_head.png", PX, head)
	head_card.position = Vector3(0.0, 0.02, 0.01)
	var screen := Node3D.new()
	screen.name = "Screen"
	screen.position = Vector3(-0.06, 0.25, 0.02)
	head.add_child(screen)
	face = _card("Face", "zero_face_loading.png", 0.0015, screen)
	var back := _quad("HeadBack", Vector2(0.78, 0.6), Color("d9cfb4"), head)
	back.position = Vector3(0.02, 0.24, -0.03)
	_paint(back, _crt_back())
	back_plate = Label3D.new()
	back_plate.name = "SerialPlate"
	back_plate.text = PLATE_TEXT
	back_plate.font_size = 28
	back_plate.pixel_size = 0.0028
	back_plate.modulate = Color("2c2a26")
	back_plate.outline_size = 0
	back_plate.position = Vector3(0.02, 0.22, -0.045)
	back_plate.rotation.y = PI
	head.add_child(back_plate)
	stage("off")

func _card(n: String, file: String, px: float, parent: Node = null) -> Sprite3D:
	var s := Sprite3D.new()
	s.name = n
	s.texture = load(ART + file) as Texture2D
	s.pixel_size = px
	s.double_sided = false
	s.shaded = false
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	(parent if parent != null else self).add_child(s)
	return s

func _quad(n: String, size: Vector2, c: Color, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	mi.rotation.y = PI
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.cull_mode = BaseMaterial3D.CULL_BACK
	mi.material_override = m
	(parent if parent != null else self).add_child(mi)
	return mi

func set_patch(on: bool) -> void:
	if chest_patch != null:
		chest_patch.visible = on

func wear_patch(on: bool) -> void:
	set_patch(on)

func stage(s: String) -> void:
	current = s
	visible = s != "off"
	shrug_t = 0.0 if s == "boot" else -1.0
	match s:
		"slump":
			head.rotation.z = 0.35
			head.position = Vector3(0.08, 0.74, 0.0)
			body.rotation.z = 0.12
			face.visible = false
			_arms(0.15, 0.4, -0.15, 0.35)
		"boot":
			head.rotation.z = 0.08
			head.position = Vector3(0.02, 0.84, 0.0)
			body.rotation.z = 0.2
			face.visible = true
			face.texture = load(ART + "zero_face_loading.png") as Texture2D
			_shrug(0.0)
		"awake":
			head.rotation.z = 0.0
			head.position = Vector3(0.0, 0.88, 0.0)
			body.rotation.z = 0.0
			face.visible = true
			face.texture = deadpan_tex()
			pose_name = "idle"
			_arms(0.08, 0.15, -0.08, 0.15)

## HQ calls this while someone is talking to him. The cinematic uses stage() and _process().
func drive(_delta: float, talking: bool) -> void:
	if current == "boot":
		pose_name = "boot"
		return
	pose_name = "talk" if talking else "idle"
	if current != "awake":
		return
	if talking:
		_arms(-0.1, 0.2, -0.7, 0.85)
		arm_l.position.z = 0.04
		arm_r.position.z = 0.07
	else:
		_arms(0.08, 0.15, -0.08, 0.15)

func _process(delta: float) -> void:
	if shrug_t < 0.0 or current != "boot":
		return
	shrug_t += delta
	var u := clampf(shrug_t / JACKET_SHRUG_S, 0.0, 1.0)
	_shrug(u)
	if u >= 1.0:
		shrug_t = -1.0

## u = 0 is the jacket on badly (one shoulder up). u = 1 is it sitting correctly.
func _shrug(u: float) -> void:
	body.rotation.z = lerpf(0.22, 0.02, u)
	var lift := 1.15 * (1.0 - smoothstep(0.0, 1.0, u))
	_arms(0.12 + lift, 0.25, -0.1, 0.2 + lift * 0.35)

func _arms(lz: float, le: float, rz: float, re: float) -> void:
	if arm_l == null:
		return
	# In front only while the shrug plays. At rest they sit behind the approved front card.
	var z := 0.08 if current == "boot" else -0.14
	arm_l.position.z = z
	arm_r.position.z = z
	arm_l.rotation.z = lz
	(arm_l.get_node("Elbow") as Node3D).rotation.z = le
	arm_r.rotation.z = rz
	(arm_r.get_node("Elbow") as Node3D).rotation.z = re

func _arm(node_name: String, x: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = node_name
	pivot.position = Vector3(x, 0.76, 0.06)
	add_child(pivot)
	var upper := _layer("Upper", _sleeve(false))
	upper.position = Vector3(0.0, -0.1, 0.0)
	pivot.add_child(upper)
	var elbow := Node3D.new()
	elbow.name = "Elbow"
	elbow.position = Vector3(0.0, -0.2, 0.0)
	pivot.add_child(elbow)
	var fore := _layer("Fore", _sleeve(true))
	fore.position = Vector3(0.0, -0.08, 0.0)
	elbow.add_child(fore)
	var hand := _layer("Hand", _hand_img())
	hand.position = Vector3(0.0, -0.16, 0.01)
	elbow.add_child(hand)
	return pivot

func _limb(node_name: String, length: float, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var cap := CapsuleMesh.new()
	cap.radius = 0.042
	cap.height = length
	mi.mesh = cap
	mi.material_override = _mat(color)
	return mi

func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.72
	return m

func _paint(mi: MeshInstance3D, img: Image) -> void:
	var m := mi.material_override as StandardMaterial3D
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.4
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

func _layer(node_name: String, img: Image) -> Sprite3D:
	var s := Sprite3D.new()
	s.name = node_name
	s.texture = ImageTexture.create_from_image(img)
	s.pixel_size = 0.0042
	s.double_sided = false
	s.shaded = false
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.alpha_scissor_threshold = 0.4
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return s

func _sleeve(fore: bool) -> Image:
	var img := Image.create(28, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 64:
		for x in 28:
			var edge := x < 2 or x > 25
			var stitch := x == 5 and y % 4 < 2
			var band := fore and y < 8
			var c := SERVO if fore else LEATHER
			if edge:
				c = INK
			elif band:
				c = LEATHER_EDGE
			elif stitch:
				c = YELLOW
			_px(img, x, y, c)
	return img

func _hand_img() -> Image:
	var img := Image.create(28, 28, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 28:
		for x in 28:
			var d := Vector2(x - 14, y - 14).length()
			if d <= 11.0:
				_px(img, x, y, HAND if d > 7.0 else PAPER)
			elif d <= 12.5:
				_px(img, x, y, INK)
	return img

func _jacket_back() -> Image:
	var img := Image.create(96, 140, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 140:
		var half := 18 + int(float(y) * 0.16)
		for x in range(48 - half, 48 + half):
			var edge: bool = abs(x - 48) >= half - 2
			var seam: bool = abs(x - 48) <= 1 and y % 5 < 2
			var c := Color("3a4048")
			if edge:
				c = PAPER
			elif seam:
				c = YELLOW
			_px(img, x, y, c)
	return img

func _crt_back() -> Image:
	var img := Image.create(120, 90, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 90:
		for x in 120:
			var dx := (float(x) - 60.0) / 54.0
			var dy := (float(y) - 45.0) / 38.0
			if dx * dx + dy * dy > 1.0:
				continue
			var c := Color("d9cfb4")
			if abs(x - 28) < 2 and y > 20 and y < 70 and (y / 5) % 2 == 0:
				c = Color("8a8172")
			if abs(y - 18) < 1 and x > 24 and x < 96:
				c = Color("6e675c")
			_px(img, x, y, c)
	for y in range(34, 58):
		for x in range(40, 82):
			var rim := x == 40 or x == 81 or y == 34 or y == 57
			_px(img, x, y, Color("c4bba6") if rim else Color("b7ad98"))
	return img

func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	img.set_pixel(x, (img.get_height() - 1) - y, c)
