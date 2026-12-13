extends Node3D

const SPEED := 4.3
const START_X := -4.85
const CLIP_START := 0.48
const SECONDS := 2.62

var heading := 0
var t := 0.0
var actor: Node3D
var cam: Camera3D
var animation: AnimationPlayer
var deck_wheels := []
var decor: Node3D
var shadow: Node3D
var remote := false
var film := false
var stamp := -1.0
var batch := false
var batch_n := 0
var batch_busy := false
const BATCH_FRAMES := 63

func _ready() -> void:
	film = OS.get_cmdline_user_args().has("film")
	var world := WorldEnvironment.new()
	var en := Environment.new()
	en.background_mode = Environment.BG_COLOR
	en.background_color = Color("778294")
	en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	en.ambient_light_color = Color("c2cee6")
	en.ambient_light_energy = .40
	en.fog_enabled = true
	en.fog_light_color = Color("7c8593")
	en.fog_density = .009
	world.environment = en;add_child(world)
	_sun(Vector3(-41,-30,0),"ffceaa",1.40)
	_sun(Vector3(-23,141,0),"b3d5f1",.44)
	decor=Node3D.new();add_child(decor)
	_street()
	var p:=load("res://assets/Fony-Placket.glb") as PackedScene
	actor=p.instantiate() as Node3D;add_child(actor)
	animation=actor.find_child("AnimationPlayer",true,false) as AnimationPlayer
	for m in actor.find_children("wheel_*","MeshInstance3D",true,false):
		var wheel := m as MeshInstance3D
		var center:=wheel.mesh.get_aabb().get_center()
		deck_wheels.append([wheel,wheel.transform,center])
	animation.play("Kickflip");animation.pause()
	cam=Camera3D.new();cam.fov=41;add_child(cam);cam.current=true
	_ui()
	_draw_time(0)
	if OS.has_feature("web"):
		remote=str(JavaScriptBridge.eval("new URLSearchParams(location.search).get('frames')",true))=="1"
		batch=str(JavaScriptBridge.eval("new URLSearchParams(location.search).get('batch')",true))=="1"
		JavaScriptBridge.eval("window.FONY_REAL_READY=true",true)

func _sun(a: Vector3,col: String,energy:float)->void:
	var l:=DirectionalLight3D.new()
	l.rotation_degrees=a;l.light_color=Color(col);l.light_energy=energy
	l.shadow_enabled=energy>1.0
	l.directional_shadow_max_distance=20.0
	l.shadow_bias=.115
	l.shadow_normal_bias=.11
	add_child(l)

func _m(col:String,rough:float=.86)->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.albedo_color=Color(col);m.roughness=rough
	return m

func _box(at:Vector3,dim:Vector3,mat:Material)->MeshInstance3D:
	var o:=MeshInstance3D.new();var b:=BoxMesh.new()
	b.size=dim;o.mesh=b;o.material_override=mat
	o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	decor.add_child(o);o.position=at;return o

func _street()->void:
	var gr:=_m("b7b8b9",.67)
	if ResourceLoader.exists("res://assets/road-Color.jpg"):
		gr.albedo_texture=load("res://assets/road-Color.jpg")
		gr.uv1_scale=Vector3(2.3,2.3,1)
	if ResourceLoader.exists("res://assets/road-NormalGL.jpg"):
		gr.normal_enabled=true;gr.normal_scale=.69;gr.normal_texture=load("res://assets/road-NormalGL.jpg")
	if ResourceLoader.exists("res://assets/road-Roughness.jpg"):
		gr.roughness_texture=load("res://assets/road-Roughness.jpg")
	for j in range(-5,6):
		for k in range(-1,2):
			var m:=MeshInstance3D.new();var tile:=PlaneMesh.new();tile.size=Vector2(4,4)
			m.mesh=tile;m.material_override=gr;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.position=Vector3(4.0*j,0,4.0*k);decor.add_child(m)
	var curb:=_m("878789");var dark:=_m("4f5258");var stripe:=_m("c4b69a")
	_box(Vector3(0,.06,-3.15),Vector3(48,.13,1.20),curb)
	_box(Vector3(0,.01,-2.55),Vector3(48,.035,.09),dark)
	for j in range(-14,15):
		_box(Vector3(1.48*j,.13,-3.13),Vector3(.038,.012,1.18),dark)
		if j%2==0:_box(Vector3(1.48*j,.006,1.43),Vector3(.79,.009,.044),stripe)
	_box(Vector3(0,.002,0),Vector3(.045,.006,5.30),_m("353437"))
	_box(Vector3(.055,.002,0),Vector3(.019,.004,5.30),_m("99928a"))
	var plaster:=_m("b0a8a2")
	if ResourceLoader.exists("res://assets/concrete-Color.jpg"):
		plaster.albedo_texture=load("res://assets/concrete-Color.jpg")
		plaster.uv1_triplanar=true
		plaster.uv1_world_triplanar=true
		plaster.uv1_scale=Vector3(1.39,1.39,1.39)
		plaster.normal_enabled=true
		plaster.normal_scale=.79
		plaster.normal_texture=load("res://assets/concrete-NormalGL.jpg")
	var frame:=_m("35383d")
	var steel:=_m("5d625f",.54)
	var aged:=_m("716259",.47)
	var rubber:=_m("4b453e")
	var rails:=_m("434146",.46)
	for j in range(-5,6):
		var x:=float(j)*5.2
		_box(Vector3(x,2.0,-4.17),Vector3(5.18,4.00,.65),plaster)
		_box(Vector3(x,2.82,-3.81),Vector3(5.20,.11,.12),steel)
		_box(Vector3(x,0.25,-3.80),Vector3(5.20,.45,.106),frame)
		_box(Vector3(x-2.54,2.0,-3.757),Vector3(.14,4.0,.092),frame)
		_box(Vector3(x+.38,1.18,-3.79),Vector3(2.93,2.36,.073),frame)
		_box(Vector3(x+.38,1.18,-3.73),Vector3(2.71,2.19,.060),steel if abs(j)%2==0 else aged)
		for k in range(13):
			var y:=.14+float(k)*.17
			_box(Vector3(x+.38,y,-3.684),Vector3(2.70,.012,.040),rails)
		_box(Vector3(x-1.73,1.18,-3.798),Vector3(.73,1.94,.082),frame)
		_box(Vector3(x-1.73,1.19,-3.73),Vector3(.67,1.85,.053),aged if abs(j)%2==0 else steel)
		_box(Vector3(x-1.50,1.11,-3.676),Vector3(.089,.035,.043),rubber)
		_box(Vector3(x+2.36,1.91,-3.712),Vector3(.046,3.83,.046),rails)
		if j%2==0:
			_box(Vector3(x-1.70,2.43,-3.72),Vector3(.57,.18,.14),rubber)
		else:
			_box(Vector3(x-2.0,.21,-3.51),Vector3(.72,.40,.29),rails)
	# Fine expansion joint and drainage line stay identifiable under the board.
	for k in range(-11,12):
		_box(Vector3(.08,.006,float(k)*.16),Vector3(.075,.006,.098),steel)
		_box(Vector3(.08,.009,float(k)*.16),Vector3(.04,.006,.07),frame)

	shadow=MeshInstance3D.new()
	var sh:=QuadMesh.new();sh.size=Vector2(1.50,1.05);shadow.mesh=sh
	var code:=Shader.new()
	code.code="shader_type spatial; render_mode unshaded, cull_disabled, depth_draw_never; void fragment(){float r=length((UV-.5)*2.0); ALBEDO=vec3(.07,.06,.08); ALPHA=(1.0-smoothstep(.07,1.0,r))*.66;}"
	var sm:=ShaderMaterial.new();sm.shader=code;shadow.material_override=sm
	add_child(shadow);shadow.rotation.x=-PI/2;shadow.position.y=.014

func _ui()->void:
	var l:=CanvasLayer.new();add_child(l)
	for spec in [[Vector2(28,24),25,"FONY / STREET SIGNAL"],[Vector2(30,59),15,"MOVING KICKFLIP  •  4.3 M/S  •  1×"],[Vector2(29,593),13,"SPACE TO REPLAY     V TO SWITCH VIEW"]]:
		var a:=Label.new();a.position=spec[0];a.text=spec[2];a.add_theme_font_size_override("font_size",spec[1]);a.add_theme_color_override("font_color",Color("fcf0e4"));a.add_theme_color_override("font_outline_color",Color("29232c"));a.add_theme_constant_override("outline_size",5);l.add_child(a)

func _physics_process(dt:float)->void:
	if batch:return
	if remote:
		var maybe: Variant = JavaScriptBridge.eval("window.FONY_SEEK===undefined ? -1 : window.FONY_SEEK",true)
		var next:=float(maybe)
		if next<0.0 or is_equal_approx(next,stamp):return
		stamp=next
		_draw_time(next)
		JavaScriptBridge.eval("window.FONY_APPLIED=%f"%next,true)
	else:
		t=minf(t+dt,SECONDS-.015) if film else fposmod(t+dt,SECONDS)
		_draw_time(t)

func _draw_time(s:float)->void:
	var x:=START_X+SPEED*s
	actor.position.x=x;shadow.position.x=x
	var clip:=clampf(s-CLIP_START,0,1.25)
	animation.seek(clip,true)
	for d in deck_wheels:
		var wheel:MeshInstance3D=d[0];var base:Transform3D=d[1];var center:Vector3=d[2]
		var spin:=Basis(Vector3(0,0,1),-(SPEED*s)/.048)
		wheel.transform=Transform3D(base.basis*spin,base.origin+base.basis*(center-spin*center))
	var u:=clampf((clip-.28)/.72,0,1)
	var apex:=sin(u*PI)
	if heading==0:
		cam.look_at_from_position(Vector3(x+2.40-s*.36,1.65+apex*.25,3.22),Vector3(x+.22,1.06+apex*.31,0.0))
	else:
		cam.look_at_from_position(Vector3(x+.46,2.57+apex*.27,4.19),Vector3(x+.13,1.06+apex*.18,0))

func _unhandled_key_input(e:InputEvent)->void:
	if not e is InputEventKey or not e.pressed or e.echo:return
	if e.physical_keycode==KEY_SPACE:t=0
	if e.physical_keycode==KEY_V:heading=1-heading;t=0


func _process(_delta:float)->void:
	if not batch or batch_busy or batch_n>=BATCH_FRAMES:return
	if not bool(JavaScriptBridge.eval("window.FONY_GO===true",true)):return
	batch_busy=true
	heading = int(batch_n >= 63)
	_draw_time(float(batch_n % 63)/24.0)
	RenderingServer.frame_post_draw.connect(_capture,CONNECT_ONE_SHOT)

func _capture()->void:
	var image:=get_viewport().get_texture().get_image()
	if image==null or image.is_empty():
		JavaScriptBridge.eval("window.FONY_ERROR='empty framebuffer';",true)
		batch_n=BATCH_FRAMES;return
	var jpg:=image.save_jpg_to_buffer(.83)
	JavaScriptBridge.eval("window.FONY_FRAMES.push('%s');"%Marshalls.raw_to_base64(jpg),true)
	batch_n+=1
	if batch_n>=BATCH_FRAMES:JavaScriptBridge.eval("window.FONY_FINISHED=true;",true)
	batch_busy=false
