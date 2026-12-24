extends RefCounted
## One coordinate system (metres, +Z south), no portals or campaign state.
const DISTRICTS = [
	["yard", "THE YARD", Vector3(0,0,0), 0xeca963, ["Dawn Line", "Coping & Manual", "Solar Catwalk"]],
	["glass_row", "GLASS ROW", Vector3(210,0,104), 0x77e4f2, ["Service Alley", "Mirror Mile", "Awning Drop"]],
	["spokes", "THE SPOKES", Vector3(245,0,-122), 0xe6a05f, ["Locker Lane", "Slipstream Run", "Flyover Chute"]],
	["old_line", "OLD LINE", Vector3(8,-8,-280), 0xd4a7f1, ["Platform Exit", "Basement Circuit", "Mezzanine Beam"]],
	["mast", "THE MAST", Vector3(-260,20,-217), 0xff4881, ["Service Switchback", "Hill Bomb", "Guys & Gantries"]],
	["stillwater_flats", "BROWNOUT FLATS", Vector3(-279,0,143), 0xf1ba80, ["Water Run", "Laundry Line", "Tank Ledge"]],
	["cold_row", "COLD ROW", Vector3(-92,0,310), 0x97f8e8, ["Lawn & Overlook", "Switch House", "Mist Catwalk"]],
	["spire", "THE SPIRE", Vector3(155,0,355), 0x83c3fd, ["Public Plaza", "Sorter Loop", "Cooling Ramp"]],
]
# Each edge starts and ends exactly at the district anchors (bidirectional).
const LINKS = [
	[[0, 0, 0], [0, 0, 36], [52, 0, 60], [52, 0, 80], [52, 0, 104], [82, 0, 104], [210, 0, 104]],
	[[210, 0, 104], [245, 0, 81], [245, 0, -122]],
	[[245, 0, -122], [245, 0, -166], [215, 0, -211], [182, 0, -244], [135, -8, -280], [8, -8, -280]],
	[[8, -8, -280], [-64, -8, -280], [-103, 0, -280], [-115, 0, -280], [-155, 4, -271], [-203, 12, -249], [-225, 20, -236], [-260, 20, -217]],
	[[-260, 20, -217], [-303, 20, -190], [-318, 18, -181], [-336, 13, -131], [-306, 9, -85], [-344, 5, -17], [-303, 0, 46], [-279, 0, 143]],
	[[-279, 0, 143], [-262, 0, 239], [-205, 0, 298], [-148, 0, 310], [-92, 0, 310]],
	[[-92, 0, 310], [-44, 0, 347], [11, 0, 355], [155, 0, 355]],
	[[155, 0, 355], [272, 0, 355], [353, 0, 311], [367, 0, 227], [341, 0, 154], [298, 0, 141], [218, 0, 147], [113, 0, 147], [52, 0, 131], [52, 0, 104], [52, 0, 80], [52, 0, 60], [0, 0, 36], [0, 0, 0]],
]
# A second surface route around the station and a Flats-to-Rust service bypass.
const BYPASSES = [
	[[245,0,-166],[251,0,-232],[220,0,-309],[174,0,-327],[87,0,-327],[-27,0,-327],[-114,0,-309],[-115,0,-280]],
	[[-279,0,143],[-213,0,143],[-148,0,122],[-85,0,104],[52,0,104]]
]
const LINK_NAMES = ["RUST AVENUE", "NORTH PLAZA", "STATION APPROACH", "TRANSMITTER ROAD",
	"HILL BOMB DESCENT", "INTAKE SERVICE ROAD", "PUBLIC LOADING ROAD", "RIVER RETURN"]
const ROUTE_ROT = [0.0, 0.4, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
const HEIGHTS = [5.0, 7.0, 7.0, 4.4, 6.0, 7.0, 6.0, 16.0]
const WIDTHS = [16.0, 17.0, 14.0, 15.0, 13.0, 16.0, 16.0, 15.0]

# Brownout Flats is the public name; the legacy district ID remains canonical.
const DISTRICT_ALIASES := {"brownout_flats": "stillwater_flats"}
const LINE_IDS := ["low", "technical", "high"]
const YARD_START := Vector3(0,0,5)
const SOUTH_GATE := Vector3(52,0,60)
const GLASS_ENTRY := Vector3(82,0,104)

static func district_anchors(d:int) -> Dictionary:
	var id:String = DISTRICTS[d][0]
	var center:Vector3 = DISTRICTS[d][2]
	var outgoing := pts(LINKS[d])
	var anchors := {
		id + "/junction": center,
		id + "/start": YARD_START if id == "yard" else center,
		id + "/gate": SOUTH_GATE if id == "yard" else outgoing[1],
		id + "/exit": outgoing[-2],
		id + "/recovery": center,
	}
	for route in routes(d):
		anchors[route.clearance] = route.points[3]
	return anchors

# Attach each bypass to a waypoint on a public link, including the approach
# and departure so the collision test crosses both junctions without resetting.
const BYPASS_CONNECTIONS := [
	{"id":"station", "entry_link":2, "entry_point":1, "approach":0, "exit_link":3, "exit_point":3, "departure":4},
	{"id":"flats_rust", "entry_link":4, "entry_point":7, "approach":6, "exit_link":0, "exit_point":4, "departure":5},
]

static func district_index(id:String) -> int:
	var canonical:String = DISTRICT_ALIASES.get(id,id)
	for d in DISTRICTS.size():
		if DISTRICTS[d][0] == canonical: return d
	return -1

static func pts(a: Array) -> PackedVector3Array:
	var result := PackedVector3Array()
	for p in a:
		result.append(Vector3(p[0],p[1],p[2]))
	return result

static func lap() -> PackedVector3Array:
	var result := PackedVector3Array()
	for edge in LINKS:
		var path := pts(edge)
		for j in range(path.size() - 1):
			result.append(path[j])
	result.append(DISTRICTS[0][2])
	return result

static func local(d: int, p: Vector3) -> Vector3:
	if d==4:
		p.z+=p.x*1.14 # keep Mast lines northwest of the steep public descent
	return DISTRICTS[d][2] + p.rotated(Vector3.UP, ROUTE_ROT[d])

static func routes(d: int) -> Array:
	var h:float = HEIGHTS[d]
	var top_spire := [
		Vector3(0,0,0),Vector3(-16,0,-15),Vector3(-37,0,-15),Vector3(-57,h*.25,-15),
		Vector3(-69,h*.43,-25),Vector3(-69,h*.64,-44),Vector3(-53,h*.84,-54),
		Vector3(-32,h,-54),Vector3(-15,h,-59),Vector3(7,h*.72,-55),Vector3(24,h*.44,-42),
		Vector3(32,h*.20,-24),Vector3(25,0,-13),Vector3(13,0,-7),Vector3(5,0,-3),Vector3.ZERO]
	var raw := [
		[Vector3.ZERO,Vector3(-14,0,23),Vector3(-30,0,42),Vector3(-48,0,42),Vector3(-65,0,25),Vector3(-65,0,11),Vector3(-41,0,9),Vector3(-24,0,15),Vector3.ZERO],
		[Vector3.ZERO,Vector3(-16,0,-1),Vector3(-27,.24,-1),Vector3(-52,.24,-1),Vector3(-62,0,-2),Vector3(-70,0,-13),Vector3(-59,0,-24),Vector3(-34,0,-24),Vector3(-15,0,-11),Vector3.ZERO],
		top_spire if d==7 else [
			Vector3.ZERO,Vector3(-16,0,-15),Vector3(-31,0,-30),Vector3(-57,h,-45),Vector3(-66,h,-55),
			Vector3(-53,h,-62),Vector3(-32,h,-62),Vector3(-23,h*.64,-48),Vector3(-19,h*.25,-31),Vector3(-13,0,-21),Vector3.ZERO]
	]
	var out := []
	for r in raw.size():
		var points := PackedVector3Array()
		for p in raw[r]:
			# Glass skate lines fan south into the court, clear of Rust Avenue.
			if d==1:
				var court:Vector3=p.rotated(Vector3.UP,PI/2)
				# Fit the court between Rust Avenue and the River Return sidewalk.
				court.z *= .345
				if p!=Vector3.ZERO: court.z+=5.0
				points.append(DISTRICTS[d][2]+court)
			else:
				points.append(local(d,p))
		var pavement := points.duplicate()
		if d==1:
			# Every court uses the same flush crossing, beyond the transit stop.
			var entrance:=Vector3(204,0,114)
			pavement[0]=entrance
			pavement[-1]=entrance
			points.insert(1,Vector3(204,0,104))
			points.insert(2,entrance)
			points.insert(points.size()-1,entrance)
			points.insert(points.size()-1,Vector3(204,0,104))
		if d == 0 and r == 0:
			# Keep both riding directions clear of the bowl ramp lip on this 7.2 m road.
			points[6].z -= 2.0
			points.insert(7,Vector3(-36,0,8.6))
		var id:String = DISTRICTS[d][0]
		out.append({"id":id + "/" + LINE_IDS[r], "start":id + "/junction",
			"end":id + "/junction", "clearance":id + "/" + LINE_IDS[r] + "/clearance",
			"recovery":id + "/recovery", "district":d,"kind":r,"name":DISTRICTS[d][4][r],"points":points,"pavement":pavement,"width":5.8 if r==2 else 7.2})
	return out

static func length(points: PackedVector3Array) -> float:
	var n:=0.0
	for i in range(1,points.size()):
		n+=points[i-1].distance_to(points[i])
	return n
