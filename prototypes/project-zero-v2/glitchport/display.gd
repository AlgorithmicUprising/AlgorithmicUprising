extends Control
const Plan=preload("res://city_plan.gd")
var city:Node3D
var map_open:=false
var font:=ThemeDB.fallback_font
var tray:=Color("#111b2bed")
var light:=Color("#ccdee4")
var muted:=Color("#8da8ba")

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _unhandled_key_input(e:InputEvent)->void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_M:
		map_open=not map_open

func _process(_dt:float)->void:
	queue_redraw()

func label_at(at:Vector2,value:String,n:int,c:Color)->void:
	draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,n,c)

func to_map(r:Rect2,p:Vector3)->Vector2:
	return r.position+Vector2((p.x+395.0)/830.0,(p.z+374.0)/805.0)*r.size

func _draw()->void:
	if city==null or city.player==null:return
	var p:CharacterBody3D=city.player
	var d:int=city.nearest_district(p.position)
	var accent:Color=city.rgb(Plan.DISTRICTS[d][3])
	var sz:=get_viewport_rect().size
	draw_rect(Rect2(30,26,413,100),tray)
	draw_rect(Rect2(30,26,4,100),accent)
	label_at(Vector2(48,48),"PROJECT ZERO     /     GLITCHPORT",14,muted)
	label_at(Vector2(48,80),Plan.DISTRICTS[d][1],28,light)
	label_at(Vector2(48,108),"%s     %02d km/h      %04d pts      ×%d" % [p.action,int(p.speed*3.6),p.points,p.chain],15,accent)
	draw_rect(Rect2(30,133,445,53),tray)
	label_at(Vector2(44,155),city.practice.prompt(p),15,light)
	if city.practice.step != city.practice.Step.FREE_SKATE:
		label_at(Vector2(44,176),"T / Back   Return to the safe street",13,muted)
	var map_size:=Vector2(650,453) if map_open else Vector2(258,215)
	var map_at:=(sz-map_size)*.51 if map_open else Vector2(sz.x-map_size.x-26,25)
	var panel:=Rect2(map_at,map_size)
	draw_rect(panel,tray)
	label_at(map_at+Vector2(13,22),"FREE SKATE     /     CITY LOOP     [M]",13,light)
	var r:=panel.grow(-16)
	r.position.y+=19
	r.size.y-=22
	for e in Plan.LINKS:
		var ps:=Plan.pts(e)
		for i in range(ps.size()-1):draw_line(to_map(r,ps[i]),to_map(r,ps[i+1]),Color("#789da8"),2.2,true)
	if map_open:
		for route in city.local_routes:
			var ps:PackedVector3Array=route.points
			for i in range(ps.size()-1):draw_line(to_map(r,ps[i]),to_map(r,ps[i+1]),city.rgb(Plan.DISTRICTS[route.district][3]).darkened(.27),1.25,true)
	for i in Plan.DISTRICTS.size():
		var at:=to_map(r,Plan.DISTRICTS[i][2])
		var dot:=Color("#ffcc8f") if i==d else Color("#95bccd")
		draw_circle(at,6 if i==d else 3.8,dot,true,-1,true)
		if map_open:label_at(at+Vector2(8,-7),Plan.DISTRICTS[i][1],12,light)
	if city.practice.step in [city.practice.Step.GATE, city.practice.Step.GLASS]:
		var target:Vector3 = city.practice.GATE if city.practice.step == city.practice.Step.GATE else city.practice.GLASS
		draw_arc(to_map(r,target),7,0,TAU,20,Color("#fff0a0"),2.0,true)
	draw_circle(to_map(r,p.position),4.8,Color("#ff6dae"),true,-1,true)
	draw_rect(Rect2(30,sz.y-73,525,45),tray)
	label_at(Vector2(44,sz.y-46),"WASD Ride   Space Ollie   F Flip   G Grind   R Reset   L Light",14,light)
	if not map_open:
		var bottom:=Vector2(sz.x-330,sz.y-126)
		draw_rect(Rect2(bottom,Vector2(304,98)),tray)
		var names:Array=Plan.DISTRICTS[d][4]
		for i in range(3):label_at(bottom+Vector2(13,23+i*28),["LOW   ","TECH   ","HIGH   "][i]+names[i],15,accent if i==0 else light)
