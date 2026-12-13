extends SceneTree

var errors:=0

func _ok(ok: bool,m: String) -> void:
	print("PASS " if ok else "FAIL ",m)
	errors+=int(not ok)

func _initialize() -> void:
	call_deferred("_verify")

func _verify() -> void:
	var doc:=GLTFDocument.new()
	var st:=GLTFState.new()
	var error:=doc.append_from_file("res://assets/Fony-Placket.glb",st)
	_ok(error==OK,"GLB loads in Godot")
	if error != OK: quit(1);return
	var node:=doc.generate_scene(st)
	root.add_child(node)
	var sk:=node.find_child("Skeleton3D",true,false) as Skeleton3D
	if sk == null:
		var all:=node.find_children("*","Skeleton3D",true,false)
		if not all.is_empty(): sk=all[0] as Skeleton3D
	var an:=node.find_child("AnimationPlayer",true,false) as AnimationPlayer
	var board:=node.find_child("Skateboard",true,false) as Node3D
	_ok(sk!=null and sk.get_bone_count()==21,"21-bone skinned character")
	_ok(an!=null and an.has_animation("Kickflip"),"Kickflip animation exists")
	_ok(board!=null,"separate skateboard object")
	if sk==null or an==null or board==null: quit(1);return
	var skin:=false
	var palette_surfaces:=0
	var translucent_optic:=false
	for m in node.find_children("*","MeshInstance3D",true,false):
		if (m as MeshInstance3D).skin!=null:
			skin=true
			for q in range((m as MeshInstance3D).mesh.get_surface_count()):
				var ma := (m as MeshInstance3D).mesh.surface_get_material(q) as StandardMaterial3D
				if ma and "scouter_lens" in ma.resource_name.to_lower():
					translucent_optic = ma.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and ma.albedo_color.a < .65
				if ma and ma.albedo_texture != null and ma.albedo_texture.get_width() == 512:
					palette_surfaces += 1
	_ok(skin,"skinned mesh binding survives import")
	_ok(translucent_optic,"the one-eye optic stays translucent in Godot")
	_ok(palette_surfaces==2,"two skinned surfaces use the embedded palette texture")
	var animation:=an.get_animation("Kickflip")
	_ok(animation.length>=1.23 and animation.length<=1.27,"1.25 s clip")
	an.play("Kickflip")
	an.pause()
	var start_up:=Vector3.ZERO
	for f in [1,15,38,53,61,76]:
		an.seek((float(f)-1.0)/60.0,true)
		sk.force_update_all_bone_transforms()
		if f==1: start_up=board.global_transform.basis.y.normalized()
		if f==38:
			_ok(board.global_transform.basis.y.normalized().dot(start_up)<-0.91,"board reaches upside-down midpoint")
		elif f in [1,15,53,61,76]:
			for s in [1,-1]:
				var ix:=sk.find_bone("Foot.L" if s>0 else "Foot.R")
				if ix<0:
					_ok(false,"foot bone found");continue
				var point:=Vector3(.234*float(s),.144,.065)
				var local_point:=sk.get_bone_global_rest(ix).affine_inverse() * (sk.global_transform.affine_inverse()*point)
				var actual:=board.global_transform.affine_inverse()*(sk.global_transform*(sk.get_bone_global_pose(ix)*local_point))
				var has_contact:=absf(actual.y)<0.018 and absf(actual.z)<.134 and absf(actual.x)<.38
				_ok(has_contact,"contact frame %d side %d deck-space %s"%[f,s,actual])
	node.queue_free()
	print("FONY_RIG_FAILURES=",errors)
	quit(int(errors!=0))
