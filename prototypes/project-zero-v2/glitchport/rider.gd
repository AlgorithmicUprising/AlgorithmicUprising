extends CharacterBody3D
const Plan=preload("res://city_plan.gd")
const FONY_ASSET="res://assets/fony.glb"
const ACTION_DURATION=1.25
var world:Node3D
var heading:=.32
var speed:=0.0
var points:=0
var chain:=0
var best_chain:=0
var action:="Ready"
var _last_floor:=Vector3.ZERO
var _charge:=0.0
var _jumping:=false
var _jump_kind:=0
var _action_time:=0.0
var _flight_duration:=1.0
var _rail_end:=Vector3.ZERO
var _rail_time:=0.0
var _animation:AnimationPlayer
var _board:Node3D
var _model:Node3D
var _board_y:=0.0
var drive_input:=true
var assist:=false
var _flip_held:=false
var _body_pivot:=Node3D.new()

func _ready()->void:
	collision_layer=2
	collision_mask=1
	floor_snap_length=.38
	floor_max_angle=deg_to_rad(52.0)
	safe_margin=.033
	var cs:=CollisionShape3D.new()
	var capsule:=CapsuleShape3D.new()
	capsule.radius=.31
	capsule.height=1.53
	cs.shape=capsule
	cs.position.y=.795
	add_child(cs)
	add_child(_body_pivot)
	if ResourceLoader.exists(FONY_ASSET):
		var scene:=load(FONY_ASSET) as PackedScene
		if scene!=null:
			_model=scene.instantiate() as Node3D
			_body_pivot.add_child(_model)
			_model.rotation.y=-PI*.5 # source skates along +X
			_animation=_model.find_child("AnimationPlayer",true,false) as AnimationPlayer
			_board=_model.find_child("Skateboard",true,false) as Node3D
			if _animation and _animation.has_animation("Kickflip"):
				_animation.play("Kickflip")
				_animation.pause()
				_animation.seek(0.0,true)
			if _board:_board_y=_board.position.y
	if _model==null:
		# Procedural debug rider is intentionally not represented as the approved character.
		_draw_box(Vector3(0,.085,0),Vector3(.30,.068,.85),0x5ccecf)
		for z in [-.28,.28]:
			for x in [-.14,.14]:_draw_box(Vector3(x,.041,z),Vector3(.085,.084,.084),0xdb9952)
		for x in [-.11,.11]:
			_draw_box(Vector3(x,.45,0),Vector3(.16,.67,.19),0x252f44)
		_draw_box(Vector3(0,1.0,-.035),Vector3(.38,.55,.22),0xffbd6f)
		_draw_box(Vector3(0,1.47,-.08),Vector3(.22,.24,.20),0xc78967)

func _draw_box(p:Vector3,s:Vector3,c:int)->void:
	var o:=MeshInstance3D.new()
	var m:=BoxMesh.new()
	m.size=s
	m.material=world.material(c)
	o.mesh=m
	o.position=p
	_body_pivot.add_child(o)

func forward()->Vector3:
	return Vector3(sin(heading),0,cos(heading))

func reset(at:Vector3)->void:
	position=at+Vector3.UP*.14
	velocity=Vector3.ZERO
	speed=0
	chain=0
	_rail_time=0
	_jumping=false
	_action_time=0
	_charge=0
	action="Reset"

func _unhandled_key_input(event:InputEvent)->void:
	if not event is InputEventKey or not event.pressed or event.echo:return
	if event.physical_keycode==KEY_R:reset(_last_floor)
	elif event.physical_keycode==KEY_L:world.cycle_light()
	elif event.physical_keycode==KEY_H:assist=not assist

func _physics_process(dt:float)->void:
	if not drive_input:return
	var throttle:=float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
	var brake:=float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN))
	var turn:=float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
	var jump:=Input.is_physical_key_pressed(KEY_SPACE)
	var flip:=Input.is_physical_key_pressed(KEY_F)
	var grind:=Input.is_physical_key_pressed(KEY_G)
	var pads:=Input.get_connected_joypads()
	if not pads.is_empty():
		var p:=pads[0]
		var stick:=Input.get_joy_axis(p,JOY_AXIS_LEFT_X)
		if absf(stick)>.18:turn=stick
		throttle=maxf(throttle,Input.get_joy_axis(p,JOY_AXIS_TRIGGER_RIGHT))
		brake=maxf(brake,Input.get_joy_axis(p,JOY_AXIS_TRIGGER_LEFT))
		jump=jump or Input.is_joy_button_pressed(p,JOY_BUTTON_A)
		flip=flip or Input.is_joy_button_pressed(p,JOY_BUTTON_X)
		grind=grind or Input.is_joy_button_pressed(p,JOY_BUTTON_Y)
	var flip_pulse:=flip and not _flip_held
	_flip_held=flip
	skate(dt,throttle,brake,turn,jump,flip_pulse,grind,Input.is_physical_key_pressed(KEY_SHIFT))

func skate(dt:float,throttle:float,brake:float,turn:float,jump:bool,flip:bool,grind:bool,boost:=false)->void:
	var grounded:=is_on_floor()
	var ceiling:=24.0 if boost else 15.5
	if brake>.12:speed=move_toward(speed,0.0,20.0*brake*dt)
	elif throttle>.08:speed=move_toward(speed,ceiling,8.4*throttle*dt)
	else:speed=move_toward(speed,0,1.18*dt if grounded else .11*dt)
	if _rail_time<=0:heading-=turn*(2.0 if grounded else .97)*dt
	if grounded:
		if position.y > -11.85: _last_floor=position
		if jump:
			_charge=minf(.62,_charge+dt)
		elif _charge>0.0:
			_jump(lerpf(6.6,10.0,_charge/.62)* (1.0 if speed>2 else .82),0)
		elif flip and not _jumping:
			_jump(8.1,1)
		if flip and _jumping:_jump_kind=1
	elif flip and _jumping and _action_time<.24:
		_jump_kind=1
	_charge=0 if not jump or not grounded else _charge
	if _jumping:_action_time+=dt
	var direction:=forward()
	if grind and not grounded and _rail_time<=0.0 and speed>2.0:
		_try_grind()
	if _rail_time>0.0:
		_rail_time-=dt
		direction=(_rail_end-position).slide(Vector3.UP).normalized()
		heading=atan2(direction.x,direction.z)
		velocity=direction*maxf(5.0,speed)
		if _rail_time<=0 or (position-_rail_end).length()<.88:
			_rail_time=0
			_jump(4.0,2)
	else:
		velocity.x=direction.x*speed
		velocity.z=direction.z*speed
		if not grounded or _jumping:velocity.y-=19.2*dt
		else:velocity.y=-1.1
	move_and_slide()
	if _jumping and is_on_floor() and _action_time>.10:
		_jumping=false
		chain+=1
		best_chain=maxi(best_chain,chain)
		points+=[15,90,75][_jump_kind]*chain
		action=["Ollie landed","Kickflip landed","50–50 landed"][_jump_kind]
	if position.y < -11.85:
		if world.practice.step != world.practice.Step.FREE_SKATE:
			world.practice.recover(self)
		else:
			var district:int = world.nearest_district(_last_floor)
			var id:String = Plan.DISTRICTS[district][0]
			reset(Plan.district_anchors(district)[id + "/recovery"])
	_body_pivot.rotation.y=heading
	if _animation and _animation.has_animation("Kickflip"):
		var t:=0.0
		if _jumping and _jump_kind==1:t=minf(ACTION_DURATION,_action_time/maxf(.2,_flight_duration)*ACTION_DURATION)
		_animation.seek(t,true)
		if _board and _model:_model.position.y=_board_y-_board.position.y

func _jump(strength:float,kind:int)->void:
	velocity.y=strength
	_jumping=true
	_action_time=0
	_jump_kind=kind
	_flight_duration=2.0*strength/19.2
	action=["Ollie","Kickflip","Grind exit"][kind]

func _try_grind()->void:
	var extent:=1.06 if assist else .74
	for rail in world.rail_lines:
		var a:Vector3=rail[0]
		var b:Vector3=rail[1]
		var p:=Geometry3D.get_closest_point_to_segment(position,a,b)
		if position.distance_to(p)>extent or velocity.y>2.4:continue
		var d:Vector3=(b-a).normalized()
		if absf(d.dot(forward()))<.55:continue
		_rail_end=b if d.dot(forward())>0 else a
		_rail_time=maxf(.2,p.distance_to(_rail_end)/maxf(5.0,speed))
		position.y=p.y+.05
		action="50–50"
		break
