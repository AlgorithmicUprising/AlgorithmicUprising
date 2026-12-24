extends SceneTree
const Plan=preload("res://city_plan.gd")
const Main=preload("res://city.tscn")
const Rider=preload("res://rider.gd")
var failures:=0
var queries:=0
var world_root:Node3D
var probe:Rider
var verbose:=false

func _initialize()->void:
	call_deferred("_run")

func require(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		if failures<35:push_error(msg)

func _run()->void:
	world_root=Main.instantiate()
	root.add_child(world_root)
	if world_root.player:world_root.player.drive_input=false
	for n in range(3):await physics_frame
	var index:={}
	var route_ids:={}
	var expected := ["yard","glass_row","spokes","old_line","mast","stillwater_flats","cold_row","spire"]
	for d in expected.size():
		require(Plan.district_index(expected[d]) == d,"District ID changed: " + expected[d])
	require(Plan.district_index("brownout_flats") == Plan.district_index("stillwater_flats") and Plan.district_index("stillwater_flats") >= 0,"Brownout alias")
	require(Plan.DISTRICTS.size()==8,"Expected eight districts")
	require(world_root.local_routes.size()==24,"Expected three skate lines per district")
	for n in Plan.DISTRICTS.size():
		var area:Array=Plan.DISTRICTS[n]
		require(not index.has(area[0]),"Duplicate district "+area[0])
		index[area[0]]=true
		var ps:=Plan.pts(Plan.LINKS[n])
		require(ps[0].is_equal_approx(area[2]),"Link starts at wrong anchor")
		require(ps[-1].is_equal_approx(Plan.DISTRICTS[(n+1)%8][2]),"Link ends at wrong anchor")
		check_surface(ps,Plan.LINK_NAMES[n])
	for r in world_root.local_routes:
		var anchors := Plan.district_anchors(r.district)
		require(not route_ids.has(r.id),"Duplicate route ID")
		route_ids[r.id] = true
		require(r.width > 0.62 and anchors.has(r.recovery) and anchors.has(r.clearance),"Missing clearance or recovery")
		require(r.points[0].is_equal_approx(anchors[r.start]) and r.points[-1].is_equal_approx(anchors[r.end]),"Local route fails to return: "+r.name)
		check_surface(r.points,r.name)
		var at:Vector3 = anchors[r.clearance]
		check_surface(PackedVector3Array([at,at]),r.id + " clearance")
	for ps in Plan.BYPASSES:check_surface(Plan.pts(ps),"Bypass")
	require(Plan.length(Plan.lap())>2000.0,"City lap not full scale")
	probe=Rider.new()
	probe.world=world_root
	probe.drive_input=false
	world_root.add_child(probe)
	for n in range(2):await physics_frame
	var track:=Plan.lap()
	await ride(track,"city clockwise",true)
	track.reverse()
	await ride(track,"city counterclockwise",true)
	for r in world_root.local_routes:
		var rp:PackedVector3Array=r.points
		await ride(rp,r.name,false)
		var reverse := rp.duplicate()
		reverse.reverse()
		await ride(reverse,r.name + " reverse",false)
	# Enter from the public road and continue past the far junction in a single sweep.
	for i in Plan.BYPASSES.size():
		var path := Plan.pts(Plan.BYPASSES[i])
		var link:Dictionary = Plan.BYPASS_CONNECTIONS[i]
		var entry := Plan.pts(Plan.LINKS[link.entry_link])
		var exit_link := Plan.pts(Plan.LINKS[link.exit_link])
		require(path[0] == entry[link.entry_point] and path[-1] == exit_link[link.exit_point],link.id + " endpoints")
		path.insert(0,entry[link.approach])
		path.append(exit_link[link.departure])
		await ride(path,"bypass %d outbound" % i,false)
		path.reverse()
		await ride(path,"bypass %d inbound" % i,false)
	for d in Plan.DISTRICTS.size():
		var id:String = Plan.DISTRICTS[d][0]
		var anchors := Plan.district_anchors(d)
		for role in ["start","gate","exit","recovery"]:
			var at:Vector3 = anchors[id + "/" + role]
			check_surface(PackedVector3Array([at,at]),id + "/" + role)
		var pad:Vector3 = anchors[id + "/recovery"]
		probe._last_floor = pad
		probe.reset(Vector3(pad.x,-16.0,pad.z))
		probe.skate(1.0/60,0,0,0,false,false,false)
		for frame in 12:
			await physics_frame
			probe.skate(1.0/60,0,0,0,false,false,false)
		require(probe.is_on_floor() and probe.position.distance_to(pad)<0.6,id + " fall recovery")
	var dawn:PackedVector3Array = world_root.local_routes[0].points
	await drive_across(dawn[6],dawn[7])
	await drive_across(dawn[7],dawn[6])
	require(world_root.practice.step == world_root.practice.Step.FREE_SKATE,"Free skate advanced practice")
	print("GLITCHPORT_QA surface_probes=%d routes=%d laps=2 failures=%d" %[queries,world_root.local_routes.size(),failures])
	quit(int(failures>0))

func check_surface(path:PackedVector3Array,name:String)->void:
	var space:=world_root.get_world_3d().direct_space_state
	for i in range(path.size()-1):
		var a:=path[i]
		var b:=path[i+1]
		var n:=maxi(1,ceili(a.distance_to(b)/4.0))
		for j in range(n+1):
			var p:=a.lerp(b,float(j)/float(n))
			var found:=false
			var seen:=[]
			for offset in [Vector3.ZERO,Vector3(.035,0,0),Vector3(0,0,.035)]:
				var at:Vector3=p+offset
				var ray:=PhysicsRayQueryParameters3D.create(at+Vector3.UP*.68,at-Vector3.UP*.35)
				ray.collision_mask=1
				ray.hit_back_faces=true
				var hit:=space.intersect_ray(ray)
				if not hit.is_empty():
					seen.append(hit.position.y)
					if absf(hit.position.y-p.y)<.60:
						found=true
						break
			queries+=1
			require(found, "%s no in-grade pavement at %s; hits %s" %[name,p,seen])

func ride(path:PackedVector3Array,label:String,whole_city:bool)->void:
	probe.reset(path[0])
	probe.points=155
	probe.chain=4
	var before:=probe.get_instance_id()
	var dist:=0.0
	var ground_fail:=0
	var travel_speed:=17.0 if whole_city else 9.0
	await physics_frame
	for k in range(path.size()-1):
		var a:=path[k]
		var b:=path[k+1]
		var intended:=b-a
		intended.y=0
		var forward:=intended.normalized()
		var track_len:=intended.length()
		var n:=maxi(1,ceili(track_len*60.0/travel_speed))
		for j in range(1,n+1):
			var next:=a.lerp(b,float(j)/n)
			var step:=Vector3(next.x-probe.position.x,0,next.z-probe.position.z)
			probe.velocity=step*60.0+Vector3.DOWN*8.0
			probe.move_and_slide()
			if probe.position.distance_squared_to(next)>2.25:
				ground_fail+=1
				if ground_fail==1:
					var contact:=probe.get_last_slide_collision()
					require(false,"%s blocked near %s (got %s, last normal %s)" % [label,next,probe.position,contact.get_normal() if contact else Vector3.ZERO])
			if ground_fail>25:break
		dist+=track_len
		if ground_fail>25:break
	require(probe.get_instance_id()==before and probe.chain==4 and probe.points==155,label+" lost rider or chain")
	if ground_fail==0:print("PASS swept traversal %s %.0f m" %[label,dist])

# Feed the same physical-key input read by the player controller. Let physics
# accelerate and move the rider unaided across the bowl-ramp junction.
func drive_across(start:Vector3,finish:Vector3)->void:
	probe.reset(start)
	probe.heading = atan2(finish.x-start.x,finish.z-start.z)
	probe.drive_input = true
	var key := InputEventKey.new()
	key.physical_keycode = KEY_W
	key.pressed = true
	Input.parse_input_event(key)
	for frame in 150:
		await physics_frame
		if probe.position.distance_to(finish) < 0.8: break
	require(probe.position.distance_to(finish) < 0.8,"W input blocked at Dawn bowl ramp")
	key = key.duplicate()
	key.pressed = false
	Input.parse_input_event(key)
	await physics_frame
	probe.drive_input = false
