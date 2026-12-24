extends RefCounted
# Four arms terminate at the edges of one junction. Sidewalk bands share the
# mitered asphalt edge; heights fall to street level inside each crossing.
const HALF := 4.0
const WALK := 2.4
const CURB := .12
const CENTER := Vector2(52,104)
var city

func build(world):
	city=world
	for path in [
		[Vector2(0,0),Vector2(0,36),Vector2(52,60),Vector2(52,100)],
		[Vector2(-85,104).move_toward(Vector2(-148,122),12),Vector2(-85,104),Vector2(48,104)],
		[Vector2(133,147),Vector2(113,147),Vector2(52,131),Vector2(52,108)],
		[Vector2(245,61),Vector2(245,81),Vector2(210,104),Vector2(208,104),Vector2(206,104),Vector2(202,104),Vector2(200,104),Vector2(56,104)]
	]:
		arm(path)
	city.block(Vector3(52,-.1,104),Vector3(8,.2,8),city.RUST_ASPHALT,true)
	for x in [-1,1]:
		for z in [-1,1]:
			# Flush corner landing connects the two accessible approaches.
			city.block(Vector3(52+x*(HALF+WALK/2),-.05,104+z*(HALF+WALK/2)),Vector3(WALK,.1,WALK),city.RUST_CONCRETE,true)
			var post:=Vector3(52+x*7.0,0,104+z*7.0)
			city.block(post+Vector3.UP*1.65,Vector3(.16,3.3,.16),0x43545a,true)
			var along:=Vector3(x,0,0) if x==z else Vector3(0,0,z)
			city.block(post+Vector3.UP*3.3,Vector3(.42,1.05,.42),0x242932)
			for i in 3:
				var lit:bool=(i==0 and along.x==0) or (i==2 and along.x!=0)
				city.block(post+along*.22+Vector3.UP*(3.62-i*.3),Vector3(.19,.19,.19),[0xde483b,0xefa943,0x51b893][i] if lit else 0x393d3b,false,false,.55 if lit else 0.0)
	# Pedestrian connection to the Glass Row stop and entrances to the skate apron.
	# Raised sidewalks ramp to a flush pedestrian crossing at the court mouth.
	for stripe in range(-5,6):
		var z:=104.0+stripe*.7
		city._slab(Vector3(202.4,.015,z),Vector3(205.6,.015,z),.32,.014,city.RUST_PAINT)
	for x in [78,154,197,204]:
		var end_z:=115.0 if x!=197 else 112.0
		var height:=0.0 if x==204 else CURB
		var ramp:=SurfaceTool.new()
		ramp.begin(Mesh.PRIMITIVE_TRIANGLES)
		strip(ramp,Vector3(x-2,height,110.4),Vector3(x+2,height,110.4),
			Vector3(x-2,0,end_z),Vector3(x+2,0,end_z))
		city._mesh_surface(ramp,city.RUST_CONCRETE,true)

func vertex(p:Vector2,h:float)->Vector3: return Vector3(p.x,h,p.y)

func strip(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3):
	# Input is left and right at the start, then left and right at the end.
	if (c-a).cross(b-a).y>0:
		city._triangle(st,a,b,c)
		city._triangle(st,b,d,c)
	else:
		city._triangle(st,a,c,b)
		city._triangle(st,b,c,d)

func arm(nodes:Array):
	var end:Vector2=nodes[-1]
	var forward:Vector2=(end-Vector2(nodes[-2])).normalized()
	var pts:=PackedVector2Array(nodes.slice(0,-1))
	for dist in [12.0,7.0,5.0,2.0,0.0]:pts.append(end-forward*dist)
	var road:=SurfaceTool.new()
	var walk:=SurfaceTool.new()
	road.begin(Mesh.PRIMITIVE_TRIANGLES)
	walk.begin(Mesh.PRIMITIVE_TRIANGLES)
	var borders:=PackedVector2Array()
	var heights:=PackedFloat32Array()
	var centerline:=PackedVector3Array()
	var widths:=PackedFloat32Array()
	for i in pts.size():
		var prev:Vector2=(pts[i]-pts[maxi(0,i-1)]).normalized()
		var next:Vector2=(pts[mini(pts.size()-1,i+1)]-pts[i]).normalized()
		if i==0:prev=next
		if i==pts.size()-1:next=prev
		var n:=Vector2(-next.y,next.x)
		var m:=(n+Vector2(-prev.y,prev.x)).normalized()
		borders.append(m/m.dot(n))
		var width:=HALF
		if i==0:
			if pts[i]==Vector2(245,61):width=8.5
			elif pts[i]==Vector2(133,147):width=7.5
			elif pts[i].x < -85:width=4.5
		widths.append(width)
		var level:=clampf((pts[i].distance_to(end)-5)/2,0,1)
		if pts[i].y==104:
			level=minf(level,clampf((absf(pts[i].x-204)-2)/2,0,1))
		heights.append(CURB*level)
		centerline.append(vertex(pts[i],0))
	city.roads.append({"points":centerline,"width":2*(HALF+WALK)})
	for j in range(1,pts.size()):
		var a:=pts[j-1];var b:=pts[j]
		var m:=borders[j-1];var n:=borders[j]
		strip(road,vertex(a-m*widths[j-1],0),vertex(a+m*widths[j-1],0),vertex(b-n*widths[j],0),vertex(b+n*widths[j],0))
		for side in [-1.0,1.0]:
			var u:Vector2=m*side;var v:Vector2=n*side
			var aa:=vertex(a+u*widths[j-1],heights[j-1]);var bb:=vertex(b+v*widths[j],heights[j])
			strip(walk,aa,vertex(a+u*(widths[j-1]+WALK),heights[j-1]),bb,vertex(b+v*(widths[j]+WALK),heights[j]))
			if heights[j-1]+heights[j]>0:
				strip(walk,aa,vertex(a+u*widths[j-1],0),bb,vertex(b+v*widths[j],0))
		var length:=a.distance_to(b)
		if b.distance_to(end)>=12:
			for mark in range(3,int(length)-2,7):
				var pos:=a.lerp(b,mark/length)
				city._slab(vertex(pos,.012),vertex(pos+(b-a).normalized()*2,.012),.12,.014,city.RUST_PAINT)
	city._mesh_surface(road,city.RUST_ASPHALT,true)
	city._mesh_surface(walk,city.RUST_CONCRETE,true)
	var lateral:=Vector2(-forward.y,forward.x)
	for j in range(-5,6):
		var p:=end+lateral*j*.7
		city._slab(vertex(p-forward*4.6,.015),vertex(p-forward*2,.015),.32,.014,city.RUST_PAINT)
	var stop:=end-forward*6.8
	# Right-hand approach lane only.
	city._slab(vertex(stop+lateral*.25,.015),vertex(stop+lateral*3.75,.015),.28,.014,city.RUST_PAINT)
