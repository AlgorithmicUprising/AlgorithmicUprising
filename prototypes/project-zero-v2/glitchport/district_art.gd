extends RefCounted
const Plan=preload("res://city_plan.gd")
var city:Node3D
var rng:=RandomNumberGenerator.new()
var lots:=0
var placed:Array=[]
var bases:Dictionary={}
var road_segments:Array=[]
var color_sets=[
	[0x6e514b,0x876a51,0x504850,0xd3ac6f],
	[0x294653,0x4a6674,0x79939a,0x89dcdf],
	[0x514450,0x624c48,0x454056,0xed9866],
	[0x3b3d50,0x46475a,0x545665,0xc38dca],
	[0x464759,0x524558,0x3a4355,0xff8493],
	[0x796564,0x8e6b66,0x5b5968,0xedba81],
	[0x526664,0x466665,0x354c60,0x90ded2],
	[0x364a69,0x4b6484,0x566a80,0x9dcaf0],
]
func _init(world:Node3D)->void:
	city=world
	rng.seed=20771212

func build()->void:
	for path in city.roads:
		var ps:PackedVector3Array=path.points
		for i in range(ps.size()-1):road_segments.append([ps[i],ps[i+1],path.width*.5])
	_waterfront()
	for d in Plan.DISTRICTS.size():
		_landmark(d)
		_blocks(d)
		_lot_props(d)
	print("GLITCHPORT_ART masonry_lots=%d" %lots)

func _waterfront()->void:
	city.block(Vector3(130,-2.8,465),Vector3(508,1,85),0x315266,false)
	for j in range(29):
		var x:=-101.0+j*16.3
		city.block(Vector3(x,-2.23,447+sin(j*3.6)*13),Vector3(6+rng.randf()*11,.04,.13),0x577b94,false,false,.08)
		city.block(Vector3(x,-.55,410),Vector3(15.8,.95,2.3),0x525c66,true)
		city.grind_rail(Vector3(x-6,.48,409.1),Vector3(x+6,.48,409.1),0x73b3c0)
	for j in range(9):
		var x:=j*44.0-12
		city.block(Vector3(x,5.4,515),Vector3(26,16+rng.randf()*26,19),0x304153,false)
		city.beam(Vector3(x,1,510),Vector3(x,18,510),.09,0x739ea5,.19)

func _distance_to_road(p:Vector3)->float:
	var best:=INF
	var pp:=Vector2(p.x,p.z)
	for a in road_segments:
		var pa:=Vector2(a[0].x,a[0].z)
		var pb:=Vector2(a[1].x,a[1].z)
		var foot:=Geometry2D.get_closest_point_to_segment(pp,pa,pb)
		best=minf(best,pp.distance_to(foot)-float(a[2]))
	return best

func _at(d:int,x:float,y:float,z:float)->Vector3:
	return Plan.local(d,Vector3(x,y,z))

func _block(d:int,x:float,y:float,z:float,s:Vector3,c:int,solid:=false,glow:=0.0)->void:
	city.block(_at(d,x,y,z),s,c,solid,false,glow,Plan.ROUTE_ROT[d])

func _label(d:int,x:float,y:float,z:float,words:String,clr:int)->void:
	city.city_sign(_at(d,x,y,z),words,clr,.65)

func _landmark(d:int)->void:
	var p:Vector3=Plan.DISTRICTS[d][2]
	match d:
		0:
			# The shelter, rooftop solar tables and a shallow, rollable bowl court.
			_block(d,30,4,-38,Vector3(28,8,15),0x705750,true)
			_block(d,30,8.3,-38,Vector3(29,.52,16),0xa88c67,false)
			for j in range(7):
				_block(d,19+j*3.7,8.85,-38,Vector3(3.5,.44,7.5),0x365c77)
				_block(d,19+j*3.7,3,-30.4,Vector3(2.2,.59,.16),0xf4ab6c,false,.48)
			_label(d,30,5.75,-29.7,"SOLAR ARCADE",0xffd286)
			for j in range(4):
				_block(d,36+float(j)*7,.22,38,Vector3(4,.45,2),0x9e786a,true)
			_block(d,43,4.4,79,Vector3(1.1,8.8,1.2),0x5c545a,true)
			_block(d,61,4.4,79,Vector3(1.1,8.8,1.2),0x5c545a,true)
			_block(d,52,8.9,79,Vector3(19,1,1),0x7b6e66,true)
			_label(d,52,9.8,79,"SOUTH GATE / RUST AVE",0xffbf81)
		1:
			_block(d,35,12,-28,Vector3(22,24,18),0x426877,true)
			for j in range(8):
				_block(d,35,1.8+j*2.5,-18.87,Vector3(20,1.52,.14),0x92d7db,false,.35)
			for j in range(5):
				_block(d,23+j*4.9,1,24,Vector3(2.7,2,1),0x597478,false)
			_block(d,31,4.8,19,Vector3(22,.35,7),0x92cad1,false)
			_label(d,31,5.7,19,"SUNBURN OPEN",0xa5ffff)
		2:
			# Wide overhead flyover; pillars are kept outside the approach lanes.
			_block(d,0,11.4,0,Vector3(168,1.45,15),0x687178,true)
			_block(d,0,12.3,0,Vector3(168,.25,14),0x394450,false)
			for x in [-77,-66,-39,-16,17,37,59,75]:
				if _distance_to_road(_at(d,x,0,0))>3:
					_block(d,x,5.4,0,Vector3(2.4,10.8,7),0x54576a,true)
			_block(d,27,2.5,-24,Vector3(21,5,8),0x654956,true)
			for j in range(9):_block(d,18+j*2.0,2.6,-19.9,Vector3(1.1,.85,.16),0xf6aa76,false,.55)
			_label(d,28,6,-18,"COURIER LOCKERS",0xffb37d)
		3:
			# Continuous station: the platform is sunken relative to its bypass.
			_block(d,1,6.4,0,Vector3(158,1.05,22),0x4f5267,true)
			for x in [-68,-45,-22,0,22,45,69]:
				for z in [-11,11]:
					if _distance_to_road(_at(d,x,0,z))>1.8:
						_block(d,x,3,z,Vector3(1.9,6.0,1.9),0x6d697c,true)
				_block(d,x,5.84,-.1,Vector3(9,.14,.35),0xe4afe5,false,.7)
			_block(d,30,1,20,Vector3(20,2,9),0x625276,true)
			_label(d,30,4.5,20,"BASEMENT CIRCUIT",0xf5b7f6)
		4:
			var b:=_at(d,29,0,-21)
			for h in [0,12,24,36,48]:
				var r:=maxf(1.5,5.8-h*.085)
				for j in range(4):
					var a:=float(j)*PI*.5
					var k:=float(j+1)*PI*.5
					var lo:=b+Vector3(cos(a)*r,h,sin(a)*r)
					var hi:=b+Vector3(cos(a)*(r-1),h+12,sin(a)*(r-1))
					city.beam(lo,hi,.47,0x9c8897)
					city.beam(lo,b+Vector3(cos(k)*r,h,sin(k)*r),.38,0x756474)
					city.beam(lo,b+Vector3(cos(k)*(r-1),h+12,sin(k)*(r-1)),.24,0x88758c)
			city.block(b+Vector3.UP*62,Vector3(1.7,1.9,1.7),0xff4c59,false,false,1.8)
			_label(d,29,6,-21,"GLITCHPORT BROADCAST",0xff7498)
		5:
			# Warm shelter and a solid bench just outside the shortcut's riding lane.
			_block(d,18,.48,4.9,Vector3(3.4,.20,.72),0x956542,true)
			for x in [16.8,19.2]:
				_block(d,x,.20,4.9,Vector3(.20,.40,.56),0x545052,true)
				_block(d,x,1.55,5.5,Vector3(.12,3.1,.12),0x805d49,true)
			_block(d,18,3.14,5.25,Vector3(5,.22,2.2),0xe7a063)
			_label(d,18,3.75,5.25,"FLATS  /  COURTYARD",0xffcc94)
			_block(d,33,6,-17,Vector3(27,12,15),0x8a6663,true)
			for j in range(7):
				_block(d,22+j*3.8,6.1,-9.25,Vector3(2,1.05,.2),0xf5c17d,false,.45)
				_block(d,22+j*3.8,4.9,-8.55,Vector3(2.9,.26,1.3),0x55546a)
			_label(d,32,12.9,-16,"STILLWATER COMMUNITY CENTER",0xffc38d)
			for j in range(6):
				var a:=p+Vector3(21+j*2.3,2.2,18.4)
				city.block(a,Vector3(1.38,1.0,.09),[0xa35465,0xab895e,0x72769b][j%3],false)
			city.beam(p+Vector3(19,2.85,18.4),p+Vector3(36,2.85,18.4),.05,0xe6b98e)
		6:
			# A pair of intake risers identifies the service entrance from the saddle.
			for x in [6.0,8.4]:
				_block(d,x,2.1,-7.8,Vector3(.50,4.2,.50),0x487d7d,true)
				_block(d,x,3.58,-7.8,Vector3(.68,.28,.68),0x96e7dd)
			_block(d,7.2,4.2,-7.8,Vector3(2.9,.5,.5),0x78bfb6)
			_label(d,7.2,5.0,-7.8,"COLD ROW  /  INTAKE",0xb2ffe8)
			for j in range(3):
				var at:=_at(d,33+j*12,0,-27)
				_block(d,33+j*12,6.8,-27,Vector3(9,13.6,9),0x547171,true)
				_block(d,33+j*12,14,-27,Vector3(10,1.4,10),0x93ada4)
				_block(d,33+j*12,15.3,-27,Vector3(6,1.15,6),0x78dcce,false,.18)
				city.beam(at+Vector3(0,3,0),at+Vector3(0,3,21),1.9,0x76999c)
			_label(d,43,7,-18,"MUNICIPAL INTAKE",0xa8ffeb)
		7:
			_block(d,36,37,22,Vector3(27,74,25),0x345070,true)
			_block(d,36,76,22,Vector3(17,4,14),0x7a9bad)
			for j in range(20):
				_block(d,36,3.4+j*3.35,9.43,Vector3(24,.68,.13),0x88b7e6,false,.4)
			for x in [22.38,47.61]:
				_block(d,x,36,9.25,Vector3(.38,71,.55),0x77aff6,false,.65)
			_label(d,36,11,9,"PUBLIC PLAZA  /  TOWER CLOSED",0x9dcbff)
	bases[d]=p

func _blocks(d:int)->void:
	var p:Vector3=Plan.DISTRICTS[d][2]
	var palette:Array=color_sets[d]
	for z in range(-5,6):
		for x in range(-5,6):
			if absi(x)+absi(z)<3 or rng.randf()<.22:continue
			var size := Vector2(rng.randf_range(11,18),rng.randf_range(10,17))
			var a := p+Vector3(x*23.0+rng.randf_range(-2,2),0,z*23.0+rng.randf_range(-2,2))
			if _distance_to_road(a)<maxf(size.x,size.y)*.74+1.4:continue
			if a.z>410 and d!=7:continue
			var clear:=true
			for other in placed:
				if a.distance_to(other)<19:clear=false;break
			if not clear:continue
			placed.append(a)
			var height:=rng.randf_range(4.7,11.8)
			if d in [1,7]:height*=rng.randf_range(1.65,3.5)
			if d==3:a.y=0.0
			var clr:int=palette[rng.randi_range(0,2)]
			var v:=Vector3(size.x,height,size.y)
			city.block(a+Vector3(0,height*.5-.1,0),v,clr,true,true)
			var levels:=int(height/2.9)
			for level in range(levels):
				var y:=1.55+level*2.88
				city.block(a+Vector3(0,y-.74,-size.y*.501),Vector3(size.x*.95,.13,.25),0x3d4a55)
				for win in range(3):
					if rng.randf()<.26:continue
					var wc:int=palette[3] if rng.randf()<.51 else 0x293947
					var glow:=.32 if wc==int(palette[3]) else 0.0
					city.block(a+Vector3((win-1)*size.x*.27,y,-size.y*.504),Vector3(size.x*.198,.96,.09),wc,false,false,glow)
					city.block(a+Vector3(size.x*.502,y,(win-1)*size.y*.28),Vector3(.09,1.1,size.y*.2),wc,false,false,glow)
					if d in [0,5] and level>0 and win%2==0:
						city.block(a+Vector3((win-1)*size.x*.27,y-.85,-size.y*.56),Vector3(size.x*.24,.16,size.y*.18),0x9a8884)
			if (x+z)%3==0:
				city.block(a+Vector3(1,height+.82,-1),Vector3(3.7,1.4,3.1),0x506577)
			lots+=1

func _lot_props(d:int)->void:
	var c:int=Plan.DISTRICTS[d][3]
	for k in range(24):
		var x:=rng.randf_range(-75,75)
		var z:=rng.randf_range(-73,73)
		var p:=_at(d,x,0,z)
		if _distance_to_road(p)<2.7 or Vector2(x,z).length()<13.0:continue
		var s:=rng.randf_range(.45,1.0)
		city.block(p+Vector3.UP*.53*s,Vector3(1.2*s,1.06*s,.85*s),0x63757c,false)
		city.block(p+Vector3.UP*.86*s,Vector3(.78*s,.052,.89*s),c,false,false,.09)
