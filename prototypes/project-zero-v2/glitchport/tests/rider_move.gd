extends SceneTree
const Main=preload("res://city.tscn")
const Rider=preload("res://rider.gd")
var ok:=true

func _initialize()->void:call_deferred("run")

func check(condition:bool,msg:String)->void:
	if not condition:ok=false;push_error(msg)

func run()->void:
	var city:=Main.instantiate()
	root.add_child(city)
	var p:=Rider.new()
	p.world=city
	p.drive_input=false
	city.add_child(p)
	p.reset(Vector3(0,0,2))
	p.heading=0
	var start:=p.position
	for j in range(66):
		await physics_frame
		p.skate(1.0/60,1,0,0,false,false,false)
	check(p.position.distance_to(start)>2.3,"Throttle did not move rider")
	var y:=p.position.y
	for j in range(76):
		await physics_frame
		p.skate(1.0/60,.25,.28,0,false,j==0,false)
		y=maxf(y,p.position.y)
	check(y>1.2,"Flip failed to leave ground")
	check(p.points>=90 and p.chain>=1,"Kickflip did not score after landing")
	check(p.action=="Kickflip landed","Kickflip outcome does not report landing")
	print("CITY_RIDER_QA ",{"passed":ok,"peak_height_m":y,"points":p.points,"model":p._model!=null})
	quit(int(not ok))
