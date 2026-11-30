extends RefCounted
## V0 playthrough harness. Chapter jumps: ?chapter=1.2 (or chapter=1.2 on the command line), and a pause-menu
## list when ?chapters=1 or after the first Act I clear (flag a1_the_yard_named).

const LIST := [
	{"id": "p1", "title": "P.1 Practice Run"},
	{"id": "p2", "title": "P.2 Run"},
	{"id": "p3", "title": "P.3 Power On"},
	{"id": "1.1", "title": "1.1 Fine Print"},
	{"id": "1.2", "title": "1.2 Water Run"},
	{"id": "1.3", "title": "1.3 Cool Roofs"},
	{"id": "1.4", "title": "1.4 Cold Row"},
	{"id": "1.5", "title": "1.5 The Breaker"},
	{"id": "1.6", "title": "1.6 Heat Break"},
]

static func ids() -> PackedStringArray:
	var out: PackedStringArray = []
	for row in LIST:
		out.append(str(row["id"]))
	return out

static func has_id(id: String) -> bool:
	return ids().has(id)

static func args() -> String:
	var line := " ".join(OS.get_cmdline_user_args())
	if OS.has_feature("web"):
		line += " " + str(JavaScriptBridge.eval("window.location.search", true))
	return line

static func requested() -> String:
	return from_args(args())

static func from_args(line: String) -> String:
	return _one(line, "chapter=")

static func dev_open() -> bool:
	return dev_from_args(args())

static func dev_from_args(line: String) -> bool:
	return line.find("chapters=1") >= 0

static func allowed(save) -> bool:
	if dev_open():
		return true
	return save != null and save.has_method("flag") and bool(save.call("flag", "a1_the_yard_named"))

static func _one(line: String, key: String) -> String:
	var at := line.find(key)
	if at < 0:
		return ""
	var raw := line.substr(at + key.length()).split("&")[0].split(" ")[0].split("#")[0]
	return raw.uri_decode() if raw.find("%") >= 0 else raw
