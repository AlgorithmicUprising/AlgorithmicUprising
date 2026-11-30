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
	var hosted := {
		"p2": "https://algorithmicuprising.com/media/uploads/3282d751-f4b2-47b5-9a0b-013e095df781-p2.mp4",
		"p3": "https://algorithmicuprising.com/media/uploads/5e8b05cf-36d3-4fcf-8c87-ddeceee8a0ef-p3.mp4",
		"p4": "https://algorithmicuprising.com/media/uploads/7a7a8620-a672-4fc3-ab71-6bc4f43fcbd1-p4.mp4",
		"a1b": "https://algorithmicuprising.com/media/uploads/d2280ec5-9726-4f01-bead-552b7e905971-a1b.mp4",
		"a13": "https://algorithmicuprising.com/media/uploads/e8cbc24f-2f99-4c53-977f-5de7f0d9ee22-a13.mp4",
		"a14": "https://algorithmicuprising.com/media/uploads/15e2b511-d1a6-4fab-80ca-833ce0fb6be0-a14.mp4",
		"a15b": "https://algorithmicuprising.com/media/uploads/856d2b38-6279-4f14-9120-cdfeb090a528-a15b.mp4",
		"a15c": "https://algorithmicuprising.com/media/uploads/8a4a2a5a-7386-4cc1-8a57-b817568b3361-a15c.mp4",
		"a16b": "https://algorithmicuprising.com/media/uploads/5bc2f715-85a4-41e2-b855-efb1193635a8-a16b.mp4",
	}
	for key in hosted:
		t.expect(video.urls.has(key), "cinematic videos: config has key %s" % key)
		var url := str(video.urls[key])
		t.expect(url == str(hosted[key]), "cinematic videos: %s is the hosted upload" % key)
		t.expect(url.begins_with("https://algorithmicuprising.com/media/uploads/"), "cinematic videos: %s stays a URL, not a file in the pack" % key)
	t.expect(video.key_for("p2_heat_alert") == "p2", "cinematic videos: P.2 maps to p2")
	t.expect(video.key_for("p3_flagged") == "p3", "cinematic videos: P.3 maps to p3")
	t.expect(video.key_for("p4_zero") == "p4", "cinematic videos: P.4 maps to p4")
	t.expect(video.key_for("a1_plan") == "a1b", "cinematic videos: 1.1B maps to a1b")
	t.expect(video.key_for("a1_first_night") == "a13", "cinematic videos: 1.3B maps to a13")
	t.expect(video.key_for("a1_benefactor") == "a14", "cinematic videos: 1.4B maps to a14")
	t.expect(video.key_for("a1_thermostat") == "a15b", "cinematic videos: 1.5B maps to a15b")
	t.expect(video.key_for("a1_lights_on") == "a15c", "cinematic videos: 1.5C maps to a15c")
	t.expect(video.key_for("a1_rain") == "a16b", "cinematic videos: 1.6B maps to a16b")
	t.expect(video.url_for("p2_heat_alert") == str(hosted["p2"]), "cinematic videos: P.2 plays the hosted file")
	t.expect(video.url_for("not_a_cinematic") == "", "cinematic videos: an unknown beat still falls back to captions")
	t.expect(video.try_begin("p2_heat_alert") == false, "cinematic videos: the desktop build does not open the web overlay")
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
