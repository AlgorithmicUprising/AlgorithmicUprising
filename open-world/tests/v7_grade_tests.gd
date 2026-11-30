extends RefCounted
## V7: the day grades stay distinct, Zero Vision is a line shader, noon carries a heat warp.

const Act1 = preload("res://scripts/story/act1.gd")

var t: Node

func run(host: Node) -> void:
	t = host
	var noon: Dictionary = Act1.PRESETS["noon"]
	var evening: Dictionary = Act1.PRESETS["evening"]
	var night: Dictionary = Act1.PRESETS["night"]
	var storm: Dictionary = Act1.PRESETS["storm"]
	t.expect(float(noon.sun_energy) > float(evening.sun_energy), "grades: noon is brighter than evening")
	t.expect(float(evening.sun_energy) > float(night.sun_energy), "grades: evening is brighter than night")
	t.expect(float(storm.sun_energy) < float(noon.sun_energy), "grades: the storm is dimmer than noon")
	t.expect(noon.sky_top != night.sky_top, "grades: noon and night are not the same sky")
	var vision := load("res://shaders/zero_vision.gdshader") as Shader
	var heat := load("res://shaders/heat_shimmer.gdshader") as Shader
	t.expect(vision != null and vision.code.find("hint_screen_texture") >= 0, "Zero Vision: edges come from the screen, not a flat green wash")
	t.expect(heat != null and heat.code.find("TIME") >= 0, "heat: the noon warp moves")
