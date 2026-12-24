extends Node3D
const Plan=preload("res://city_plan.gd")
const Rider=preload("res://rider.gd")
const Display=preload("res://display.gd")
const DistrictArt=preload("res://district_art.gd")
const Street=preload("res://street.gdshader")
var roads:Array=[]
var local_routes:Array=[]
var batches:Dictionary={}
var materials:Dictionary={}
var ground_materials:Dictionary={}
const RUST_ASPHALT := 0x33424d
const RUST_CONCRETE := 0xafa695
const RUST_PAINT := 0xc6ad70
const RUST_EDGE := 0xc4beae
var rail_lines:Array=[]
var collision_body:=StaticBody3D.new()
var player:CharacterBody3D
var view:Camera3D
var overlay:Control
var world_env:Environment
var sun:DirectionalLight3D
var time_mode:=0
var aerial:=false
var rust_street = preload("res://rust_street.gd").new()
var practice = preload("res://practice.gd").new()

func _ready()->void:
	add_child(collision_body)
	_setup_lighting()
	# Ground catch below the station; no ocean or empty-floor gaps on the lap.
	block(Vector3(0,-15.0,0),Vector3(1000,3.0,1000),0x182330,true)
	# One public network, with a single road surface for the shared Yard/Rust segment.
	for i in Plan.LINKS.size():
		var path:=Plan.pts(Plan.LINKS[i])
		if i==0:
			rust_street.build(self)
			continue
		if i==1:
			path=path.slice(1) # Match the straight end of the Rust-to-North Plaza taper.
			path[0]=Vector3(245,0,61)
		if i==Plan.LINKS.size()-1:
			path.resize(path.size()-6)
			path[-1]=Vector3(133,0,147) # Rust Avenue and the Yard reuse the outbound pavement.
		_road(path,Plan.WIDTHS[i],RUST_ASPHALT if i == 0 else 0x33424c,16+float(i%2))
		var label_a:=path[0].lerp(path[1],.57)
		var label_b:=path[1]-path[0]
		label_b.y=0
		city_sign(label_a+label_b.normalized().cross(Vector3.UP)*(Plan.WIDTHS[i]*.48)+Vector3.UP*3.65,Plan.LINK_NAMES[i],Plan.DISTRICTS[i][3],.45)
	for bypass in Plan.BYPASSES:
		var points:=Plan.pts(bypass)
		if points[-1]==Vector3(52,0,104):
			points.resize(points.size()-1)
			points[-1]=points[-1].move_toward(points[-2],12)
		_road(points,9.0,0x34434b,1.0)
	for d in Plan.DISTRICTS.size():
		var center:Vector3=Plan.DISTRICTS[d][2]
		var color:int=Plan.DISTRICTS[d][3]
		if d not in [1,4]:junction(center,12.4,0x48545c)
		for r in Plan.routes(d):
			local_routes.append(r)
			var points:PackedVector3Array=r.pavement
			var kind:int=r.kind
			_road(points,r.width,[0x48535a,0x4b3f52,0x38515c][kind],float(kind+1)*.15)
			if kind==1:
				grind_rail(points[2]+Vector3(.8,.43,.7),points[3]+Vector3(.8,.43,.7),color)
				grind_rail(points[5]+Vector3(.0,.42,-1.8),points[6]+Vector3(.0,.42,-1.8),color)
			elif kind==2:
				grind_rail(points[4]+Vector3(0,.40,1.7),points[5]+Vector3(0,.40,1.7),color)
			var marker:=points[1]
			var marked_line:bool = d in [2,3,4,5,6,7]
			var nameplate:String = str(r.name).to_upper()
			var entry := city_sign(marker+Vector3(0,2.25,0),nameplate+"  /  IN" if marked_line else nameplate,color,.35)
			if marked_line:
				entry.set_meta("route_entry",r.id)
				var finish:Vector3 = points[-2].lerp(points[-3],0.32)
				var exit_sign := city_sign(finish+Vector3.UP*2.0,nameplate+"  /  RETURN",color,.30)
				exit_sign.set_meta("route_exit",r.id)
			block(marker + Vector3(0,.04,0),Vector3(3.3,.06,.46),color,false,false,.37)
		var district_name:String = Plan.DISTRICTS[d][1]
		if d in [2,3,4,5,6,7]:
			var recovery_id:String = Plan.DISTRICTS[d][0] + "/recovery"
			var pad:Vector3 = Plan.district_anchors(d)[recovery_id]
			var pad_sign := city_sign(pad+Vector3(1.1,4.75,-4),district_name+"  /  SAFE RETURN",color,.58)
			pad_sign.set_meta("recovery_pad",recovery_id)
		else:
			city_sign(center+Vector3(1.1,4.75,-4),district_name,color,.92)
	var station_bypass := Plan.pts(Plan.BYPASSES[0])
	var east_fork := station_bypass[0]
	var west_fork := station_bypass[-1]
	city_sign(east_fork+Vector3(8,3,3),"OLD LINE  ↖    SURFACE  ↑",0xe5c998,.47)
	city_sign(west_fork+Vector3(2,3,8),"OLD LINE  ↑    SURFACE  ←",0xe5c998,.47)
	# A short public slipway joins the existing waterfront loading road to the
	# landward side of the seawall. Its foot meets the quay below street grade.
	_road(PackedVector3Array([Vector3(43,0,355),Vector3(43,-.4,382),Vector3(43,-1.1,406),Vector3(62,-1.1,406)]),8.0,0x58636b,0.2)
	city_sign(Vector3(45,1.35,401),"STREET RETURN  /  LOADING ROAD",0x97f8e8,.38)
	city_sign(Vector3(48,2.5,103),"BROWNOUT FLATS  /  SHORTCUT WEST",0xf1ba80,.40)
	# Keep the public tower frontage level with the river road at its kerb.
	_road(PackedVector3Array([Vector3(191,0,355),Vector3(191,0,364.5)]),8.0,0x48535a,.15)
	_loading_dock()
	_fill_terrain()
	_yard_bowl()
	city_sign(Vector3(58,3,60),"SOUTH GATE  /  RUST AVE",0xf0cc86,.58)
	_glass_row_stop()
	var entry_lamp := OmniLight3D.new()
	entry_lamp.position = Vector3(82,3.8,110)
	entry_lamp.light_color = Color("#ffe1b8")
	entry_lamp.light_energy = 1.4
	entry_lamp.omni_range = 11.0
	add_child(entry_lamp)
	var art:=DistrictArt.new(self)
	art.build()
	_flush_batches()
	if "--no-player" not in OS.get_cmdline_user_args():
		player=Rider.new()
		player.world=self
		add_child(player)
		player.position=Plan.YARD_START + Vector3.UP * 0.1
		view=Camera3D.new()
		view.fov=69
		view.far=940
		add_child(view)
		view.position=Vector3(-7,8,-12)
		view.look_at(player.position+Vector3.UP)
		view.current=true
		var layer:=CanvasLayer.new()
		add_child(layer)
		overlay=Display.new()
		overlay.city=self
		layer.add_child(overlay)
	print("GLITCHPORT_READY districts=%d local_lines=%d lap_m=%.1f" %[Plan.DISTRICTS.size(),local_routes.size(),Plan.length(Plan.lap())])

	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.GLITCHPORT_READY = true",true)

func _setup_lighting()->void:
	world_env=Environment.new()
	world_env.background_mode=Environment.BG_COLOR
	world_env.background_color=Color("#38465f")
	world_env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	world_env.ambient_light_color=Color("#acbee0")
	world_env.ambient_light_energy=.79
	world_env.ambient_light_sky_contribution=0.0
	world_env.fog_enabled=true
	world_env.fog_density=.0015
	world_env.fog_light_color=Color("#68788e")
	var world:=WorldEnvironment.new()
	world.environment=world_env
	add_child(world)
	sun=DirectionalLight3D.new()
	sun.light_color=Color("#ffd5ae")
	sun.light_energy=1.12
	sun.rotation_degrees=Vector3(-38,-36,0)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=130.0
	add_child(sun)

func cycle_light()->void:
	time_mode=(time_mode+1)%3
	world_env.background_color=[Color("#38465f"),Color("#9eaec5"),Color("#171d3b")][time_mode]
	world_env.fog_light_color=[Color("#68788e"),Color("#b0bccd"),Color("#353857")][time_mode]
	sun.light_energy=[1.12,1.34,.36][time_mode]
	sun.light_color=[Color("#ffd5ae"),Color("#fff0dc"),Color("#8bafff")][time_mode]
	world_env.ambient_light_energy=[.79,.89,.55][time_mode]

func rgb(n:int)->Color:
	return Color.from_rgba8((n>>16)&255,(n>>8)&255,n&255)

func material(n:int,glow:=0.0)->StandardMaterial3D:
	var key:=Vector2i(n,int(glow*100))
	if materials.has(key): return materials[key]
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=rgb(n)
	mat.roughness=.86
	if glow>0:
		mat.emission_enabled=true
		mat.emission=rgb(n)
		mat.emission_energy_multiplier=glow
	materials[key]=mat
	return mat

func block(p:Vector3,s:Vector3,c:int,solid:=false,roof:=false,glow:=0.0,yaw:=0.0)->void:
	var key:=Vector3i(c,int(glow*100),int(not solid))
	var b:=Basis(Vector3.UP,yaw)
	if not batches.has(key):batches[key]=[]
	batches[key].append(Transform3D(b.scaled_local(s),p))
	if solid:
		var cs:=CollisionShape3D.new()
		var shape:=BoxShape3D.new()
		shape.size=s
		cs.shape=shape
		cs.position=p
		cs.rotation.y=yaw
		collision_body.add_child(cs)
	if roof:
		block(p+Vector3(0,s.y*.5+.13,0),Vector3(s.x+.3,.3,s.z+.3),0x798999,false,false,.0,yaw)

func beam(a:Vector3,b:Vector3,width:float,color:int,glow:=0.0)->void:
	var d:=b-a
	if d.length_squared()<.0001:return
	var k:=Vector3i(color,int(glow*100),1)
	if not batches.has(k):batches[k]=[]
	var basis:=Basis(Quaternion(Vector3.BACK,d.normalized())).scaled_local(Vector3(width,width,d.length()))
	batches[k].append(Transform3D(basis,(a+b)*.5))

func _flush_batches()->void:
	for k in batches:
		var values:Array=batches[k]
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		var m:=BoxMesh.new()
		m.size=Vector3.ONE
		if k.x in [RUST_CONCRETE,RUST_PAINT,RUST_EDGE]:
			m.material=_rust_material(k.x)
		else:
			m.material=material(k.x,k.y*.01)
		mm.mesh=m
		mm.instance_count=values.size()
		for i in values.size():mm.set_instance_transform(i,values[i])
		var inst:=MultiMeshInstance3D.new()
		inst.multimesh=mm
		if k.z==1:inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(inst)
	batches.clear()

func city_sign(p:Vector3,value:String,color:int,size:float)->Label3D:
	var label:=Label3D.new()
	label.text=value
	label.font_size=44
	label.pixel_size=size/44.0
	label.outline_size=8
	label.outline_modulate=Color("#122029")
	label.modulate=rgb(color)
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.position=p
	label.no_depth_test=false
	add_child(label)
	return label

func grind_rail(a:Vector3,b:Vector3,c:int)->void:
	rail_lines.append([a,b])
	beam(a,b,.092,c,.35)
	for i in range(5):
		var at:=a.lerp(b,float(i)/4.0)
		beam(at-Vector3.UP*.42,at,.085,0x769099)

func junction(p:Vector3,r:float,tint:int)->void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var v:=Vector3()
	for j in range(20):
		var a:=TAU*float(j)/20.0
		var b:=TAU*float(j+1)/20.0
		v=p+Vector3(0,.005,0)
		_triangle(st,v,v+Vector3(cos(a),0,sin(a))*r,v+Vector3(cos(b),0,sin(b))*r)
	_mesh_surface(st,tint,true)

func _triangle(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3)->void:
	st.set_normal(Vector3.UP)
	st.add_vertex(a)
	st.set_normal(Vector3.UP)
	st.add_vertex(b)
	st.set_normal(Vector3.UP)
	st.add_vertex(c)

func _road(points:PackedVector3Array,w:float,tint:int,lane:float)->void:
	roads.append({"points":points,"width":w})
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var edges:=PackedVector3Array()
	for k in points.size():
		var before:=points[k]-points[maxi(0,k-1)]
		var after:=points[mini(k+1,points.size()-1)]-points[k]
		before.y=0;after.y=0
		if before.length_squared()<.001:before=after
		if after.length_squared()<.001:after=before
		var p:=before.normalized().cross(Vector3.UP)
		var q:=after.normalized().cross(Vector3.UP)
		var miter:=(p+q).normalized()
		if miter.length_squared()<.01:miter=q
		edges.append(miter*w*.5/maxf(.54,miter.dot(q)))
	for j in range(points.size()-1):
		var a:=points[j]
		var b:=points[j+1]
		var flat:=Vector3(b.x-a.x,0,b.z-a.z).normalized()
		var right:=flat.cross(Vector3.UP)
		var aw:=a+edges[j]
		var bw:=b+edges[j+1]
		var ae:=a-edges[j]
		var be:=b-edges[j+1]
		_triangle(st,aw,be,ae)
		_triangle(st,aw,bw,be)
		var run:=a.distance_to(b)
		for side in [-1,1]:
			var edge:=right*(w*.5-.25)*float(side)
			if tint == RUST_ASPHALT:
				_slab(a+edge+Vector3.UP*.014,b+edge+Vector3.UP*.014,.115,.012,RUST_EDGE)
			else:
				beam(a+edge+Vector3.UP*.02,b+edge+Vector3.UP*.02,.045,0xb8ad88)
			if lane>5.0:
				for n in range(1,ceili(run/15.0)):
					var q:=a.lerp(b,minf(float(n)*15.0/run,.96))+edge
					beam(q,q+Vector3.UP*4.8,.12,0x344954)
					beam(q+Vector3.UP*4.8,q+Vector3.UP*4.8-edge.normalized()*1.15,.115,0xc7d9df,.32)
		if lane>5.0:
			for shade_side in [-1.0,1.0]:
				var off:=right*(w*.5+.89)*float(shade_side)
				var pad:=Vector3.UP*.022
				_slab(a+off+pad,b+off+pad,1.67,.11,RUST_CONCRETE if tint == RUST_ASPHALT else 0x626971)
				for k in range(1,ceili(run/3.6)):
					var pos:=a.lerp(b,minf(.991,float(k)*3.6/run))+off+Vector3.UP*.088
					beam(pos-right*.77,pos+right*.77,.04,0x3e4952)
		if lane>5.0:
			for n in range(1,ceili(run/6.4)):
				var start:=minf(n*6.4/run,.97)
				var end:=minf(start+2.4/run,.99)
				if tint == RUST_ASPHALT:
					_slab(a.lerp(b,start)+Vector3.UP*.014,a.lerp(b,end)+Vector3.UP*.014,.15,.012,RUST_PAINT)
				else:
					beam(a.lerp(b,start)+Vector3.UP*.024,a.lerp(b,end)+Vector3.UP*.024,.07,0xc2ac72)
	_mesh_surface(st,tint,true)

func _mesh_surface(st:SurfaceTool,tint:int,solid:bool)->void:
	var m:=st.commit()
	if tint in [RUST_ASPHALT,0x806e61,0x686f77]:
		ground_materials[tint] = _rust_material(RUST_ASPHALT if tint == RUST_ASPHALT else RUST_CONCRETE)
	elif not ground_materials.has(tint):
		var surface_mat:=ShaderMaterial.new()
		surface_mat.shader=Street
		surface_mat.set_shader_parameter("tint",rgb(tint))
		surface_mat.set_shader_parameter("terrain_tint",tint==0xffffff)
		ground_materials[tint]=surface_mat
	m.surface_set_material(0,ground_materials[tint])
	var instance:=MeshInstance3D.new()
	instance.mesh=m
	instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
	if solid:
		var shape:=m.create_trimesh_shape()
		shape.backface_collision=true
		var c:=CollisionShape3D.new()
		c.shape=shape
		collision_body.add_child(c)

func _fill_terrain()->void:
	var all_segments:Array=[]
	for path in roads:
		var points:PackedVector3Array=path.points
		for j in range(points.size()-1):all_segments.append([points[j],points[j+1]])
	const CELL:=14.0
	const NX:=57
	const NZ:=59
	var grid:=PackedVector3Array()
	var swatches:=PackedColorArray()
	for iz in range(NZ):
		for ix in range(NX):
			var p:=Vector2(-392+CELL*ix,-374+CELL*iz)
			var best:=INF
			var y:=0.0
			var below:=INF
			for link in all_segments:
				var a:Vector3=link[0]
				var b:Vector3=link[1]
				var aa:=Vector2(a.x,a.z)
				var bb:=Vector2(b.x,b.z)
				if absf(p.x-(aa.x+bb.x)*.5)>absf(aa.x-bb.x)*.5+125.0 or absf(p.y-(aa.y+bb.y)*.5)>absf(aa.y-bb.y)*.5+125.0:continue
				var d:=bb-aa
				var u:=clampf((p-aa).dot(d)/maxf(d.length_squared(),.01),0,1)
				var ds:=p.distance_squared_to(aa+d*u)
				var h:=lerpf(a.y,b.y,u)
				if ds<best:
					best=ds
					y=h
				if ds<670.0:below=minf(below,h)
			if below<INF:y=minf(below,y)
			y-=.63+smoothstep(1.0,34.0,sqrt(best))*.44
			y=lerpf(y,-4.4,smoothstep(397.0,434.0,p.y))
			var sw:=Color("#455257") if p.y<275 else Color("#4d625a")
			if y<-3.0:sw=Color("#354851")
			sw*=.84+.15*sin(float(ix)*1.7+float(iz)*2.32)**2
			sw.a=1
			grid.append(Vector3(p.x,y,p.y))
			swatches.append(sw)
	var terrain:=SurfaceTool.new()
	terrain.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(NZ-1):
		for x in range(NX-1):
			var i:=z*NX+x
			for k in [i,i+1,i+NX,i+1,i+1+NX,i+NX]:
				terrain.set_color(swatches[k])
				terrain.add_vertex(grid[k])
	terrain.generate_normals()
	_mesh_surface(terrain,0xffffff,true)

func _unhandled_input(e:InputEvent)->void:
	if player == null: return
	var start := false
	var recover := false
	if e is InputEventKey and e.pressed and not e.echo:
		start = e.physical_keycode == KEY_ENTER
		recover = e.physical_keycode == KEY_T
	elif e is InputEventJoypadButton and e.pressed:
		start = e.button_index == JOY_BUTTON_START
		recover = e.button_index == JOY_BUTTON_BACK
	if start and practice.step in [practice.Step.FREE_SKATE, practice.Step.COMPLETE]:
		practice.start(player)
	elif recover and practice.step != practice.Step.FREE_SKATE:
		practice.recover(player)

func _physics_process(_dt:float)->void:
	if player != null: practice.update(player)

func _unhandled_key_input(e:InputEvent)->void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_O:
		aerial=not aerial

func nearest_district(p:Vector3)->int:
	var best:=INF
	var found:=0
	for i in Plan.DISTRICTS.size():
		var dist:=p.distance_squared_to(Plan.DISTRICTS[i][2])
		if dist<best:
			best=dist
			found=i
	return found

func _process(dt:float)->void:
	if view==null:return
	if aerial:
		view.position=view.position.lerp(Vector3(228,410,570),1.0-exp(-3.0*dt))
		view.look_at(Vector3(-6,0,6))
		return
	var f:Vector3=player.forward()
	if OS.has_feature("web") and Engine.get_process_frames()%20==0:
		JavaScriptBridge.eval("if (location.search.includes('qa=1')) window.GLITCHPORT_POS=[%.3f,%.3f,%.3f]" %[player.position.x,player.position.y,player.position.z],true)
	var want:Vector3=player.position-f*8.3+Vector3.UP*4.1
	view.position=view.position.lerp(want,1.0-exp(-6.0*dt))
	var aim:Vector3=player.position+f*4.8+Vector3.UP*1.75
	if aim.distance_squared_to(view.position)>.1:view.look_at(aim,Vector3.UP)

func _slab(a:Vector3,b:Vector3,width:float,depth:float,tint:int)->void:
	var d:=b-a
	if d.length()<.01:return
	var k:=Vector3i(tint,0,1)
	if not batches.has(k):batches[k]=[]
	var basis:=Basis(Quaternion(Vector3.BACK,d.normalized())).scaled_local(Vector3(width,depth,d.length()))
	batches[k].append(Transform3D(basis,(a+b)*.5))

func _rust_material(tint:int)->ShaderMaterial:
	if ground_materials.has(tint): return ground_materials[tint]
	var concrete := tint == RUST_CONCRETE
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://rust_avenue.gdshader")
	mat.set_shader_parameter("asphalt_color",preload("res://assets/rust-avenue/concrete-Color.jpg") if concrete else preload("res://assets/rust-avenue/road-Color.jpg"))
	mat.set_shader_parameter("asphalt_normal",preload("res://assets/rust-avenue/concrete-NormalGL.jpg") if concrete else preload("res://assets/rust-avenue/road-NormalGL.jpg"))
	mat.set_shader_parameter("asphalt_roughness",preload("res://assets/rust-avenue/road-Roughness.jpg"))
	mat.set_shader_parameter("finish",1 if concrete else (0 if tint == RUST_ASPHALT else 2))
	mat.set_shader_parameter("pigment",rgb(tint))
	ground_materials[tint] = mat
	return mat

func _stop_lettering(at:Vector3,words:String,height:float,color:int)->void:
	var label := Label3D.new()
	label.text = words
	label.font_size = 96
	label.pixel_size = height/96.0
	label.outline_size = 0
	label.modulate = rgb(color)
	label.position = at
	label.rotation.y = -PI/2
	add_child(label)

func _glass_row_stop()->void:
	# Transit repair stop set back from Rust Avenue. Its enamel blade faces
	# incoming riders; the low canopy keeps the city junction in view.
	var base := Vector3(197,0,112)
	block(base+Vector3(1,.09,0),Vector3(10,.18,5),RUST_CONCRETE)
	block(base+Vector3(-2,3.2,0),Vector3(.42,6.4,3.5),0x243d42)
	block(base+Vector3(-2.23,4.9,0),Vector3(.06,3.25,3.32),0xbad6bd)
	block(base+Vector3(-2.23,2.40,0),Vector3(.06,1.58,3.32),0x244c54)
	_stop_lettering(base+Vector3(-2.28,5.35,0),"02",1.65,0x203c40)
	_stop_lettering(base+Vector3(-2.28,3.85,0),"GLASS ROW",.48,0x203c40)
	_stop_lettering(base+Vector3(-2.28,2.66,0),"EAST  →",.53,0xd0ebd8)
	_stop_lettering(base+Vector3(-2.28,2.04,0),"SKATE SERVICE",.25,0xd0ebd8)
	for x in [0.0,4.0]:
		block(base+Vector3(x,1.65,1.6),Vector3(.17,3.3,.17),0x455355)
		block(base+Vector3(x,.36,.75),Vector3(.16,.72,.55),0x484b47)
	block(base+Vector3(2,.72,.75),Vector3(5,.14,.67),0x795a41)
	block(base+Vector3(2,3.34,.15),Vector3(6.6,.21,3.75),0x394545)
	block(base+Vector3(2,3.19,-1.48),Vector3(6.35,.055,.07),0xd9eacb,false,false,.26)
	for x in range(7):
		block(base+Vector3(-.8+x*.9,3.5,.15),Vector3(.055,.08,3.5),0x697777)
	# Concrete kick plates and bolted braces on the existing public gate.
	for x in [43.0,61.0]:
		block(Vector3(x,.43,79),Vector3(1.35,.86,1.45),RUST_CONCRETE)
		beam(Vector3(x,6.1,79),Vector3(x+signf(52-x)*2.6,8.45,79),.17,0x56574f)
		for z in [78.36,79.64]:
			block(Vector3(x,1.65,z),Vector3(.86,.15,.045),RUST_PAINT)

# The dedicated loading apron catches a missed transfer clear of Rust Avenue.
func _loading_dock()->void:
	_road(PackedVector3Array([Vector3(74,0,115),Vector3(77,0,118),Vector3(150,0,118),Vector3(154,0,114)]),7.0,0x495252,.2)
	_road(PackedVector3Array([Vector3(90,0,118),Vector3(101,2.4,118),Vector3(104,2.4,118)]),4.0,0x806e61,0.2)
	_road(PackedVector3Array([Vector3(109,2.9,118),Vector3(122,2.9,118),Vector3(138,0,118)]),4.0,0x686f77,0.2)
	city_sign(Vector3(90,2.4,121),"DOCK BANK  /  OLLIE TO ROOF",0xffcb81,.40)
	city_sign(Vector3(113,1.5,115),"STREET EXIT  /  CENTER LANE",0x90dce7,.32)
	city_sign(Vector3(112,1.7,111),"RUST AVE  /  GLASS ROW EAST",0x90dce7,.42)
	city_sign(Vector3(139,2.5,121),"STREET RETURN  /  YARD WEST",0xffcb81,.40)

func _yard_bowl()->void:
	var c:=Vector3(-40,0,26)
	var body:=SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	const RINGS:=12
	const SIDES:=48
	for j in range(RINGS):
		var f:=float(j)/RINGS
		var g:=float(j+1)/RINGS
		for k in range(SIDES):
			var a:=TAU*float(k)/SIDES
			var b:=TAU*float(k+1)/SIDES
			var p0:=c+Vector3(cos(a)*f*11,.18+1.48*f*f*f,sin(a)*f*11)
			var p1:=c+Vector3(cos(b)*f*11,.18+1.48*f*f*f,sin(b)*f*11)
			var p2:=c+Vector3(cos(b)*g*11,.18+1.48*g*g*g,sin(b)*g*11)
			var p3:=c+Vector3(cos(a)*g*11,.18+1.48*g*g*g,sin(a)*g*11)
			if j>0:_triangle(body,p0,p1,p2)
			_triangle(body,p0,p2,p3)
			if j==RINGS-1:
				var mid:=(a+b)*.5
				if absf(cos(mid))>.28:
					beam(p2+Vector3.UP*.06,p3+Vector3.UP*.06,.12,0xe4bc8b,.13)
					_triangle(body,p3,p2,Vector3(p2.x,.02,p2.z))
					_triangle(body,p3,Vector3(p2.x,.02,p2.z),Vector3(p3.x,.02,p3.z))
	_mesh_surface(body,0x69737b,true)
	_road(PackedVector3Array([Vector3(-40,0,9),Vector3(-40,1.66,15)]),4.0,0x7b858c,.2)
	_road(PackedVector3Array([Vector3(-40,1.66,37),Vector3(-40,0,42)]),4.0,0x7b858c,.2)
	city_sign(Vector3(-50,2.6,24),"DAWN BOWL",0xffbb81,.37)
