extends Node
## Hosted stand-in for nine Act I cinematics. Same delivery as the intro: an HTML video overlay on the web
## build, URL from data/cinematic_videos.json, never a file inside the pack. An empty URL, a native build, or a
## video that errors falls back to the caption cutscene (cinematic.gd). A browser that blocks unmuted autoplay
## leaves the overlay up with Click to play; that is not a missing file. Hold ui_accept for 1s to skip; a skip
## still counts as the video having played so the cinematic's end state lands.

const JsonFile = preload("res://scripts/json_file.gd")
const PATH := "res://data/cinematic_videos.json"
const SKIP_HOLD_S := 1.0
const ID_TO_KEY := {
	"p2_heat_alert": "p2",
	"p3_flagged": "p3",
	"p4_zero": "p4",
	"a1_plan": "a1b",
	"a1_first_night": "a13",
	"a1_benefactor": "a14",
	"a1_thermostat": "a15b",
	"a1_lights_on": "a15c",
	"a1_rain": "a16b",
}

var urls := {}
var state := "idle"   # idle, playing, ended, missing
var held := 0.0

func _ready() -> void:
	load_config()

func load_config() -> void:
	var d = JsonFile.read(PATH)
	var doc: Dictionary = d if typeof(d) == TYPE_DICTIONARY else {}
	var v = doc.get("videos", {})
	urls = v if typeof(v) == TYPE_DICTIONARY else {}

func key_for(cid: String) -> String:
	return str(ID_TO_KEY.get(cid, ""))

func url_for(cid: String) -> String:
	var key := key_for(cid)
	if key == "" or not urls.has(key):
		return ""
	return str(urls[key]).strip_edges()

## True only when a web overlay actually started. False means the caller should play captions now.
func try_begin(cid: String) -> bool:
	var url := url_for(cid)
	if url == "" or not OS.has_feature("web"):
		return false
	if not _show(url):
		return false
	state = "playing"
	held = 0.0
	return true

func cancel() -> void:
	state = "idle"
	held = 0.0
	_hide()

## "" while the video is up. "ended" (played or skipped) or "missing" (error) once, then idle.
func take_if_done() -> String:
	if state != "ended" and state != "missing":
		return ""
	var done := state
	state = "idle"
	_hide()
	return done

func _process(delta: float) -> void:
	if state != "playing":
		return
	if Input.is_action_pressed("ui_accept"):
		held += delta
		if held >= SKIP_HOLD_S:
			state = "ended"
			return
	else:
		held = 0.0
	var js := str(JavaScriptBridge.eval("(window.AU_CINE&&window.AU_CINE.state)||''", true))
	if js == "ended" or js == "missing":
		state = js

func _show(url: String) -> bool:
	var js := """
(function(url){
  var old = document.getElementById('pz-cine');
  if (old) old.remove();
  window.AU_CINE = {state:'playing'};
  var box = document.createElement('div');
  box.id = 'pz-cine';
  box.style.cssText = 'position:fixed;inset:0;z-index:80;background:#000;display:flex;align-items:center;justify-content:center';
  var v = document.createElement('video');
  v.setAttribute('playsinline','');
  v.autoplay = true;
  v.controls = false;
  v.style.cssText = 'width:100%%;height:100%%;object-fit:contain;background:#000';
  v.src = url;
  v.onended = function(){ window.AU_CINE.state = 'ended'; };
  v.onerror = function(){ window.AU_CINE.state = 'missing'; };
  box.appendChild(v);
  document.body.appendChild(box);
  var p = v.play();
  if (p && p.catch) p.catch(function(){
    window.AU_CINE.state = 'tap';
    var tap = document.createElement('button');
    tap.type = 'button';
    tap.textContent = 'Click to play';
    tap.style.cssText = 'position:absolute;left:50%%;top:50%%;transform:translate(-50%%,-50%%);font:18px sans-serif;padding:12px 18px;background:#d6ff4a;color:#14140f;border:0;cursor:pointer';
    tap.onclick = function(ev){
      ev.stopPropagation();
      var again = v.play();
      if (again && again.then) again.then(function(){ window.AU_CINE.state = 'playing'; tap.remove(); });
    };
    box.appendChild(tap);
  });
  return true;
})(%s)
""" % JSON.stringify(url)
	var ok = JavaScriptBridge.eval(js, true)
	return bool(ok)

func _hide() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("(function(){var n=document.getElementById('pz-cine');if(n)n.remove();if(window.AU_CINE)window.AU_CINE.state='idle';})()", true)
