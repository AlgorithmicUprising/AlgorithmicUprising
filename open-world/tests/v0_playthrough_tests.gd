extends RefCounted
## V0 harness: the nine cinematic URL keys, the chapter list, and a next-objective point for 1.1.

const Video = preload("res://scripts/story/cinematic_video.gd")
const Chapters = preload("res://scripts/story/chapters.gd")
const Act1 = preload("res://scripts/story/act1.gd")
const JsonFile = preload("res://scripts/json_file.gd")

var t: Node

func run(host: Node) -> void:
	t = host
	var video := Video.new()
	video.load_config()
	var keys := ["p2", "p3", "p4", "a1b", "a13", "a14", "a15b", "a15c", "a16b"]
	for key in keys:
		t.expect(video.urls.has(key), "cinematic videos: config has key %s" % key)
		t.expect(str(video.urls[key]) == "", "cinematic videos: %s stays empty until the file is uploaded (pack stays clear of MP4s)" % key)
	t.expect(video.key_for("p2_heat_alert") == "p2", "cinematic videos: P.2 maps to p2")
	t.expect(video.key_for("p3_flagged") == "p3", "cinematic videos: P.3 maps to p3")
	t.expect(video.key_for("p4_zero") == "p4", "cinematic videos: P.4 maps to p4")
	t.expect(video.key_for("a1_plan") == "a1b", "cinematic videos: 1.1B maps to a1b")
	t.expect(video.key_for("a1_first_night") == "a13", "cinematic videos: 1.3B maps to a13")
	t.expect(video.key_for("a1_benefactor") == "a14", "cinematic videos: 1.4B maps to a14")
	t.expect(video.key_for("a1_thermostat") == "a15b", "cinematic videos: 1.5B maps to a15b")
	t.expect(video.key_for("a1_lights_on") == "a15c", "cinematic videos: 1.5C maps to a15c")
	t.expect(video.key_for("a1_rain") == "a16b", "cinematic videos: 1.6B maps to a16b")
	t.expect(video.url_for("p2_heat_alert") == "", "cinematic videos: empty URL means the caption cutscene")
	t.expect(video.try_begin("p2_heat_alert") == false, "cinematic videos: no overlay until a URL is set")
	var ids := Chapters.ids()
	for id in ["p1", "p2", "p3", "1.1", "1.2", "1.3", "1.4", "1.5", "1.6"]:
		t.expect(ids.has(id), "chapters: list includes %s" % id)
	t.expect(Chapters.from_args("?chapter=1.4") == "1.4", "chapters: ?chapter=1.4")
	t.expect(Chapters.from_args("chapter=p2") == "p2", "chapters: chapter=p2")
	t.expect(Chapters.dev_from_args("?chapters=1") == true, "chapters: ?chapters=1 opens the list before a clear")
	t.expect(Chapters.dev_from_args("") == false, "chapters: the list stays shut with no flag and no clear")
	var act := Act1.new()
	var doc = JsonFile.read("res://data/missions/act1_scenes.json")
	act.def = doc if typeof(doc) == TYPE_DICTIONARY else {}
	act.scene = "1.1"
	act.state = "step"
	var steps: Array = act.sdef().get("steps", [])
	var goals: Dictionary = {}
	for step in steps:
		if typeof(step) == TYPE_DICTIONARY and str(step.get("do", "")) == "goals":
			goals = step
			break
	act.step = goals
	act.done_goals = {}
	var at := act.marker_at()
	t.expect(absf(at.x - 243.2) < 0.2 and absf(at.z - -26.0) < 0.2, "beacon: 1.1 points at Zero's workbench (%.1f, %.1f)" % [at.x, at.z])
	act.done_goals = {"zero": true}
	var next := act.marker_at()
	t.expect(next.distance_to(at) > 1.0 or next.y > 500.0, "beacon: a finished goal is not the marker")
