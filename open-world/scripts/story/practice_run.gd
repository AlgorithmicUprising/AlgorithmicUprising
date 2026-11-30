extends Node
## M1 (Nov 19 2026): story mode, P.1 Practice Run, in the current park. Idle until start(); free roam never sees it.
## Wires the player's skate events (player_controller.gd skate_event) into the mission framework (mission_runner.gd),
## the score and combo speed system (combo_meter.gd), the line (line_tracker.gd) and the barks (barks.gd), and shows it
## all through story_hud.gd, the arcade marquee and the dead CRT (story_world.gd). Text plus synthesized SFX only
## (story/sfx.gd). No voice audio, no music.
##
## Act I (Nov 19 2026, P.1 Practice Run v2 + milestone M2): Zero coaches by TEXT on Fony's phone (story_hud.gd phone
## thread, header "???" until P.4) and speaks aloud through the window CRT only a few times. After the first clean line
## he offers the deal (one breaker, thirty amps); the heat alert interrupts on the first beat of the Zero Score, 90 s
## after the deal or 15 s idle, and hands off to CINEMATIC P.2 The heat alert and CINEMATIC P.3 Flagged
## (cinematic.gd, data/missions/prologue_cinematics.json). The playable slice ends there for now; P.2 Run is M3.

const Runner = preload("res://scripts/mission/mission_runner.gd")
const Combo = preload("res://scripts/mission/combo_meter.gd")
const Line = preload("res://scripts/mission/line_tracker.gd")
const Barks = preload("res://scripts/mission/barks.gd")
const World = preload("res://scripts/story/story_world.gd")
const Hud = preload("res://scripts/story/story_hud.gd")
const Sfx = preload("res://scripts/story/sfx.gd")
const JsonFile = preload("res://scripts/json_file.gd")
const Autopilot = preload("res://scripts/story/story_autopilot.gd")
const Protagonist = preload("res://scripts/front/protagonist.gd")
const Cinematic = preload("res://scripts/story/cinematic.gd")
const P2Run = preload("res://scripts/story/p2_run.gd")
const P3Power = preload("res://scripts/story/p3_power_on.gd")
const Act1 = preload("res://scripts/story/act1.gd")
const CinematicVideo = preload("res://scripts/story/cinematic_video.gd")
const Chapters = preload("res://scripts/story/chapters.gd")
const TEXT_SPEAKERS := ["TEXT ???", "TEXT FONY", "TYPING ???", "TYPING FONY", "DRAFT FONY", "PHONE", "ALERT", "WAIT"]
const BLIP_S := 0.2
const IDLE_SPEED := 0.6

const DEF_PATH := "res://data/missions/p1_practice_run.json"
const SPEED_GOAL_CHECK := 5.5
const SETTLE_S := 0.35              # pending tricks bank once he has been rolling clean this long
const CARD_S := 5.5
const LOCKED_GRINDS := ["5o", "board"]   # plan: 5-0 unlocks in 1.5, boardslide in Act II

var main: Node
var player: Node
var flow: Node
var active := false
var def := {}
var runner = Runner.new()
var combo = Combo.new()
var line = Line.new()
var barks = Barks.new()
var hud: CanvasLayer
var sfx: Node
var dressing: Node3D
var lighting := {}
var queue: Array = []               # [[speaker, text], ...]
var talk_left := 0.0
var talking := ""
var card_left := 0.0
var voice_heard := false
var face_on := false
var zero_score := 0
var best_line := 0
var settle := 0.0
var pipe_visit := ""
var pipe_scored := false
var rail_kind := ""
var prompt_shown := ""
var free_bark_clock := 0.0
var spoken: Array = []              # tests / probes: every line shown, "SPEAKER|text"
var saved_player := {}
var npc_hidden: Array = []
var autopilot: Node = null
# P.1 v2 / M2
var contact := false                # Beat 0 has run: Zero has texted (bail and free-skate barks may fire)
var rail_bailed := false            # 6A played (picks 6B "Better." over 6C "Clean.")
var hesitated := {}                 # objective id -> its hesitation text was queued (once)
var deal_state := ""                # "" / queued / offered
var p2_state := ""                  # "" / armed / handoff / cinematic / done
var p2_clock := 0.0
var idle_clock := 0.0
var nudged := false
var line_text_cd := 0.0
var line_broken_said := false
var blip_left := 0.0
var bb_clock := 0.0
var phase := "p1"                   # p1 / p2_alert / p3_flagged / slice_end
var cinematic: Node = null
var video: Node = null
var video_cid := ""
var marker: MeshInstance3D
var run: Node = null                # MISSION P.2 Run (p2_run.gd), Act I M3
var power: Node = null              # MISSION P.3 Power On (p3_power_on.gd), Act I M4
var act1: Node = null               # Act I scenes 1.1 to 1.4B (act1.gd)
var p2_reason := ""                 # tests / probes: beat / timeout / idle
var p2_pending_beat := false        # beat the Zero Score while the deal was still being offered: alert right after it

func bind(host: Node) -> void:
	main = host
	player = host.player
	flow = host.flow
	process_mode = Node.PROCESS_MODE_PAUSABLE

func toggle() -> void:
	if active:
		stop()
	else:
		start()

## resume (front end, Load Game): a mission saved mid-run picks up at its last checkpoint instead of starting over.
## The P key and ?story=p1 keep starting P.1 from the top (resume false), as in M1.
## OPEN: the band chooses the song under the P.4 title card. Empty plays nothing and loads no file.
const P4_TITLE_SONG := ""

func p4_title_song() -> void:
	if P4_TITLE_SONG == "":
		return

func start(resume := false) -> bool:
	if active or player == null:
		return false
	var data = JsonFile.read(DEF_PATH)
	if typeof(data) != TYPE_DICTIONARY:
		push_error("P.1 mission definition missing")
		return false
	def = data
	runner = Runner.new()
	var loaded: Dictionary = runner.load_def(def)
	if not bool(loaded.get("ok", false)):
		push_error("P.1 mission definition rejected: %s" % loaded)
		return false
	runner.objective_started.connect(_on_objective_started)
	runner.objective_done.connect(_on_objective_done)
	runner.save_requested.connect(_on_save)
	combo = Combo.new()
	line = Line.new()
	line.setup(PackedStringArray(def.line.steps), float(def.line.limit_s))
	barks = Barks.new()
	barks.setup(def.get("barks", {}), 1119)
	active = true
	queue.clear()
	spoken.clear()
	talk_left = 0.0
	talking = ""
	# save v2: merge mission progress from disk (free roam never reads its save back)
	flow.save.load_story_user(flow.save_path)
	var rec: Dictionary = flow.save.mission(runner.id)
	zero_score = int(rec.get("zero_score", 0))
	best_line = int(rec.get("best_score", 0))
	voice_heard = flow.save.flag("p1_voice_heard")
	face_on = flow.save.flag("p1_crt_face")
	if player != null:
		player.grip_tape = flow.save.flag("upgrade_grip_tape")
	contact = false
	rail_bailed = flow.save.flag("p1_rail_bail_said")
	hesitated = {}
	deal_state = "offered" if flow.save.flag("p1_deal_offered") else ""
	p2_state = ""
	p2_clock = 0.0
	idle_clock = 0.0
	nudged = false
	line_text_cd = 0.0
	line_broken_said = false
	blip_left = 0.0
	bb_clock = 0.0
	phase = "p1"
	p2_reason = ""
	p2_pending_beat = false
	# the world
	dressing = World.build(main.world_sim)
	lighting = World.dawn(main)
	if zero_score > 0:
		World.marquee(dressing, "ZERO SCORE\n" + Hud.fmt(zero_score))
	World.crt(dressing, false, face_on)
	hud = Hud.new()
	hud.name = "StoryHud"
	add_child(hud)
	sfx = Sfx.new()
	sfx.name = "StorySfx"
	add_child(sfx)
	cinematic = Cinematic.new()
	cinematic.name = "Cinematic"
	cinematic.setup(self)
	cinematic.finished.connect(_on_cinematic_done)
	add_child(cinematic)
	video = CinematicVideo.new()
	video.name = "CinematicVideo"
	add_child(video)
	_make_marker()
	run = P2Run.new()
	run.name = "P2Run"
	run.setup(self)
	run.finished.connect(_on_run_finished)
	add_child(run)
	power = P3Power.new()
	power.name = "P3Power"
	power.setup(self)
	power.finished.connect(_on_power_finished)
	add_child(power)
	act1 = Act1.new()
	act1.name = "Act1"
	act1.setup(self)
	act1.finished.connect(_on_act1_finished)
	add_child(act1)
	var jump := Act1.jump_requested()
	var chapter := Chapters.requested()
	if jump == "" and chapter.begins_with("1.") and act1.sdef(chapter).size() > 0:
		jump = chapter
	if chapter == "p2" or chapter == "p3":
		rec["state"] = "done"
		rec["completions"] = maxi(1, int(rec.get("completions", 0)))
		for f in ["story_started", "p1_contact", "p1_deal_offered", "p2_heat_alert_seen", "p3_flagged_seen", "p2_run_started"]:
			flow.save.set_flag(f)
		if chapter == "p3":
			flow.save.set_flag("p2_run_done")
	if jump != "" and act1.sdef(jump).size() > 0:
		# review / dev jump (?act1_from=1.2): the Prologue and the earlier Act I scenes count as done
		rec["state"] = "done"
		rec["completions"] = maxi(1, int(rec.get("completions", 0)))
		for f in ["story_started", "p1_contact", "p1_deal_offered", "p2_heat_alert_seen", "p3_flagged_seen", "p2_run_started", "p2_run_done", "p3_power_started", "p3_power_done", "p4_zero_seen", "zero_named"]:
			flow.save.set_flag(f)
		for f in act1.order():
			flow.save.set_flag(str(act1.sdef(str(f)).get("flag", "")), false)
		act1.mark_before(jump)
	var phone: Dictionary = def.get("phone", {})
	hud.phone_set_status(str(phone.get("status", "NO SIM · Wi-Fi: YARD-PUBLIC")))
	hud.phone_header(str(phone.get("sender", "???")), str(phone.get("subline", "")))
	for l in phone.get("preloaded", []):
		hud.say_text("???", str(l[1]), false, true)
	_hide_free_roam(true)
	saved_player = {"spawn": player.spawn_position, "yaw": player.spawn_yaw, "locked": player.locked_grinds.duplicate()}
	player.locked_grinds = LOCKED_GRINDS.duplicate()
	if not player.skate_event.is_connected(_on_skate):
		player.skate_event.connect(_on_skate)
	flow.save.set_flag("story_started")
	flow.save.story["current"] = runner.id
	var saved_state := str(rec.get("state", ""))
	if int(rec.get("completions", 0)) > 0 or flow.save.flag("p2_heat_alert_seen"):
		# replay: the tutorial is done; straight to the line with the board up on the marquee
		runner.from_save(rec)
		_teleport("line")
		contact = true
		hud.set_objective(runner.title, "Run the line: bowl, quarter, rail. Beat the Zero Score.")
		if flow.save.flag("p4_zero_seen"):
			# after CINEMATIC P.4: in the lit arcade with Zero, then the next Act I scene (or the slice end)
			power.enter_done()
			p4_end_state()
			_start_act1(false)
		elif flow.save.flag("p3_power_done"):
			# saved between the breaker and P.4: P.4 plays
			power.enter_done()
			phase = "p3_power"
			_play_cinematic("p4_zero")
		elif flow.save.flag("p2_run_done"):
			# P.3 Power On was under way (or next): back into the dark arcade, fuses found stay found
			_say_all([["SYSTEM", "Loaded. Inside the arcade."]])
			_start_power()
		elif flow.save.flag("p3_flagged_seen"):
			# P.2 Run was under way: back to its last checkpoint
			_say_all([["SYSTEM", "Loaded. Still running."]])
			_start_run(str(flow.save.mission(P2Run.ID).get("checkpoint", "")))
		elif flow.save.flag("p2_heat_alert_seen"):
			# saved between the two cinematics: the drone is still coming
			_say_all([["SYSTEM", "Loaded. The heat alert has gone out."]])
			_play_cinematic("p3_flagged")
		else:
			_say_all([["SYSTEM", "Practice Run (replay). T puts you back at the bowl."]])
			# the deal was offered (or the save predates it): the heat alert is still on its way
			deal_state = "offered"
			_arm_p2()
	elif resume and (saved_state == "active" or saved_state == "failed"):
		runner.from_save(rec)
		runner.resume()
		contact = true
		var o: Dictionary = runner.current()
		_teleport(str(o.get("spawn", "yard")))
		_say_all([["SYSTEM", "Loaded. Back at the checkpoint: %s." % str(o.get("text", ""))]])
	else:
		_teleport("yard")
		# Beat 0: P.1 starts on the intro's last frame (the first text is already in the thread)
		contact = true
		flow.save.set_flag("p1_contact")
		_say_all(def.get("intro", []))
		runner.start()
	_refresh_hud()
	if demo_requested():
		start_autopilot()
	return true

## Review aid (story_autopilot.gd): story_demo=1 on the command line, or ?story=p1&story_demo=1 on the web build.
static func demo_requested() -> bool:
	if OS.get_cmdline_user_args().has("story_demo=1"):
		return true
	return OS.has_feature("web") and "story_demo=1" in str(JavaScriptBridge.eval("window.location.search", true))

func start_autopilot() -> Node:
	if autopilot != null:
		return autopilot
	autopilot = Autopilot.new()
	autopilot.name = "StoryAutopilot"
	autopilot.setup(self)
	add_child(autopilot)
	return autopilot

## The top-left district / WALK label: hidden on the end card only (back on when the story stops).
func _district_label(on: bool) -> void:
	if main == null:
		return
	for n in ["zone_label", "mode_label"]:
		var l = main.get(n)
		if l is Label:
			l.visible = on

func stop() -> void:
	if not active:
		return
	active = false
	_district_label(true)
	if player.skate_event.is_connected(_on_skate):
		player.skate_event.disconnect(_on_skate)
	player.combo_top_mult = 1.0
	player.combo_push_mult = 1.0
	player.locked_grinds = saved_player.get("locked", [])
	player.spawn_position = saved_player.get("spawn", player.spawn_position)
	player.spawn_yaw = saved_player.get("yaw", player.spawn_yaw)
	if cinematic != null:
		if cinematic.playing:
			cinematic.playing = false
		cinematic.set_shot("game")
		cinematic.queue_free()
		cinematic = null
	if run != null:
		run.pilot = {}
		run.teardown()
		run.queue_free()
		run = null
	if act1 != null:
		act1.teardown()
		act1.queue_free()
		act1 = null
	if power != null:
		power.pilot = {}
		power.teardown()
		power.queue_free()
		power = null
	player.input_enabled = true
	World.restore(lighting)
	lighting = {}
	if dressing != null:
		dressing.queue_free()
		dressing = null
	if hud != null:
		hud.queue_free()
		hud = null
	if sfx != null:
		sfx.queue_free()
		sfx = null
	_hide_free_roam(false)
	flow.save.story["current"] = ""
	if autopilot != null:
		autopilot.queue_free()
		autopilot = null
		player.external_move_active = false
		player.external_move = Vector2.ZERO
	flow.persist()

## T (provisional key): back to the current objective's spawn, or to the bowl for the line.
func retry() -> void:
	if not active:
		return
	if power != null and power.active():
		# P.3: on foot in the arcade; T does nothing here (the sweep is the clock)
		return
	if act1 != null and act1.active():
		# Act I scenes: T does nothing (falls and drones put you back at the last checkpoint)
		return
	if run != null and run.active():
		# P.2 Run: back to the last checkpoint (the drones reset behind you)
		if run.state == "run":
			run._restart()
		return
	if phase == "slice_end" and flow.save.flag("p2_run_done"):
		# after the slice: run P.2 again from the Yard
		_start_run("yard")
		return
	combo.pending.clear()
	line.reset()
	runner.retry()
	var o: Dictionary = runner.current()
	_teleport(str(o.get("spawn", "line")) if not o.is_empty() else "line")

func _process(delta: float) -> void:
	if not active:
		return
	if hud != null and hud.has_method("set_signal") and (act1 == null or not act1.active()):
		hud.set_signal(0)
	if _drain_video():
		if hud != null:
			hud.story_chrome(false)
		_marker_tick()
		_publish()
		return
	_marker_tick()
	if hud != null:
		hud.story_chrome(not (in_cinematic() or phase == "slice_end"))
	_district_label(phase != "slice_end")
	_tick_talk(delta)
	_tick_world(delta)
	if in_cinematic():
		_publish()
		return
	if run != null and run.active():
		run.tick(delta)
		_settle(delta)
		_refresh_run_hud()
		_publish()
		return
	if power != null and power.active():
		power.tick(delta)
		_publish()
		return
	if act1 != null and act1.active():
		act1.tick(delta)
		hud.show_combo(false)  # Act I scenes score in the box above; the skate-combo box would sit at 0
		_publish()
		return
	if card_left <= 0.0:
		runner.tick(delta)
	combo.tick(delta)
	barks.tick(delta)
	line_text_cd = maxf(0.0, line_text_cd - delta)
	if line.tick(delta):
		hud.toast("LINE TIMED OUT")
		if line_text_cd <= 0.0 and (runner.current_id() == "line" or runner.state == "done"):
			line_text_cd = float(def.get("line_text_cooldown_s", 30.0))
			_say_all(def.beats.get("line_timeout", []))
	player.combo_top_mult = combo.top_speed_mult()
	player.combo_push_mult = combo.push_mult()
	var flat_v := Vector2(player.velocity.x, player.velocity.z).length()
	if player.skating and player.is_on_floor() and flat_v >= SPEED_GOAL_CHECK:
		runner.notify("speed", {"speed": flat_v})
	if main.zone_at(player.global_position) == "BOWL" and player.global_position.y < -2.0 and player.skating:
		_line_step("bowl")
	_settle(delta)
	_prompt()
	_free_barks(delta)
	_p2_trigger(delta)
	_refresh_hud()
	_publish()

# ------------------------------------------------------------------ skate events

func _on_skate(what: String, info: Dictionary) -> void:
	if not active:
		return
	if OS.get_environment("AU_PILOT_DEBUG") == "1":
		print("skate ", what, " ", info, " obj=", runner.current_id(), " pos=", player.global_position.snapped(Vector3(0.01, 0.01, 0.01)))
	match what:
		"callout":
			if str(info.get("kind", "")) == "bail":
				_bail()
			elif str(info.get("kind", "")) == "trick":
				combo.trick(str(info.get("text", "")))
		"trick_land":
			runner.notify("trick_land", {"trick": str(info.get("trick", ""))})
			_bank()
		"kick_up":
			runner.notify("kick_up", info)
		"drop_on":
			runner.notify("drop_on", info)
		"enter":
			pipe_visit = str(info.get("pipe", ""))
			pipe_scored = false
		"exit_flat":
			_quarter(float(info.get("peak", 0.0)))
			_bank()
		"lip_launch":
			_quarter(99.0)
		"qp_rolled_out":
			_quarter(99.0)
			_bank()
		"landed_transition", "landed_flat", "kickturn_end", "bs_air_land":
			_bank()
		"grind_lock":
			combo.grind_start()
			rail_kind = str(player.grind.kind) if player.grind != null and "kind" in player.grind else "rail"
		"grind_end", "grind_pop":
			var tricks: Array = player.grind_last.get("tricks", ["5050"])
			var names: Array = []
			for t in tricks:
				names.append(player.GRIND_TRICKS[t].name if player.GRIND_TRICKS.has(t) else str(t))
			var pts: int = combo.grind_done(names, float(player.grind_last.get("distance", 0.0)))
			_banked(pts)
			runner.notify("grind_clean", {"first": str(tricks[0]) if not tricks.is_empty() else "", "kind": rail_kind})
			if rail_kind == "rail":
				_line_step("rail")

func _quarter(peak: float) -> void:
	if pipe_scored:
		return
	pipe_scored = true
	if peak >= combo.TRANSITION_MIN_PEAK:
		combo.trick("TRANSITION", combo.TRANSITION_POINTS)
	runner.notify("quarter", {"peak": peak, "pipe": pipe_visit})
	_line_step("quarter")

func _bank() -> void:
	_banked(combo.land())

func _banked(pts: int) -> void:
	settle = 0.0
	if pts <= 0:
		return
	if sfx != null:
		sfx.play("bank", 1.0 + 0.06 * float(combo.multiplier() - 1))
	hud.toast("+%s  x%d" % [Hud.fmt(pts), int(combo.last_bank.get("mult", 1))])

## Fallback bank: anything still pending once he is rolling clean on the ground (no air, no rail, no bail).
func _settle(delta: float) -> void:
	if combo.pending.is_empty():
		settle = 0.0
		return
	var clean: bool = player.is_on_floor() and player.grind == null and player.ramp_mode == "" and not player.pipe_air and player.bail_time <= 0.0 and (player.trick == "" or player.trick == "land") and player.qp_state == ""
	settle = settle + delta if clean else 0.0
	if settle >= SETTLE_S:
		_bank()

func _bail() -> void:
	if act1 != null and act1.active():
		act1.on_bail()
		if sfx != null:
			sfx.play("bail")
		return
	if run != null and run.active():
		# P.2 Run: a bail only costs time (the drones close in); no Practice Run barks
		combo.bail()
		if sfx != null:
			sfx.play("bail")
		return
	combo.bail()
	runner.fail("bail")
	if line.bail():
		hud.toast("LINE BROKEN")
		if not line_broken_said and runner.current_id() == "line":
			line_broken_said = true
			_say_all(def.beats.get("line_broken", []))
			return
	if sfx != null:
		sfx.play("bail")
	if runner.current_id() == "rail" and not rail_bailed and _near_rail(7.0):
		# 6A: the first rail bail gets Zero's angle text (P.1 v2; the CRT has not spoken yet)
		rail_bailed = true
		flow.save.set_flag("p1_rail_bail_said")
		var angle := float(player.grind_last.get("angle_deg", -1.0))
		var said := _words(int(round(angle))) if angle > 1.0 else "forty-one"
		_say_all(_fill(def.beats.rail_bail_first, {"angle": said}))
		flow.persist()
	elif contact:
		_say_all(barks.pick("bail", _flags()), "", "bark")

func _near_rail(radius: float) -> bool:
	for node in get_tree().get_nodes_in_group("grind_rail"):
		if node is Node3D and str(node.get("kind")) == "rail" and node.global_position.distance_to(player.global_position) < radius:
			return true
	var r = main.world_sim.get_node_or_null("GrindRail")
	return r != null and r.global_position.distance_to(player.global_position) < radius

# ------------------------------------------------------------------ the line and the Zero Score

func _line_step(step: String) -> void:
	var on_line: bool = (runner.current_id() == "line" or runner.state == "done") and not (act1 != null and act1.active())
	if not on_line:
		return
	var r: String = line.step(step, combo.score)
	if r == "step" and step != "bowl":
		hud.toast("LINE: " + step.to_upper())
	if r != "done":
		return
	_line_scored(line.finish(combo.score))

## A finished line: the first sets the Zero Score (and queues the deal); later ones may beat it (and bring the alert).
func _line_scored(score: int) -> void:
	var best: bool = flow.save.note_score(runner.id, score)
	best_line = maxi(best_line, score)
	if sfx != null:
		sfx.play("objective")
	if zero_score <= 0:
		zero_score = zero_for(score, int(def.zero_score.get("round_to", 500)))
		flow.save.mission(runner.id)["zero_score"] = zero_score
		World.marquee(dressing, "ZERO SCORE\n" + Hud.fmt(zero_score))
		if sfx != null:
			sfx.play("marquee")
		hud.toast("LINE  " + Hud.fmt(score))
		_say_all(_fill(def.beats.zero_score_set, {"zero": Hud.fmt(zero_score)}))
		runner.notify("line_done", {"score": score})
		if deal_state == "" and not flow.save.flag("p1_deal_offered"):
			# Beat 10: the deal, 4 s after the Zero Score lines (first run only)
			deal_state = "queued"
			flow.save.set_flag("p1_deal_offered")
			_say_all(def.beats.get("deal", []), "", "deal")
		else:
			_arm_p2()
	else:
		hud.toast("LINE  " + Hud.fmt(score) + ("   NEW BEST" if best else ""))
		if score > zero_score:
			var first: bool = not runner.is_done("beat_zero") and not flow.save.flag("p1_zero_beaten")
			runner.notify("line_beat", {"score": score})
			if first:
				flow.save.set_flag("p1_zero_beaten")
				_say_all(def.beats.zero_score_beaten)
				# Beat 12: the first beat of the Zero Score brings the heat alert (after Zero concedes)
				if p2_state == "armed" or deal_state != "":
					_fire_p2("beat")
	flow.persist()

## Script: "ZERO SCORE: 4,000. (The number is set just above whatever the player scored.)" Next multiple of round_to
## strictly above the first line's score (provisional rule).
static func zero_for(score: int, round_to := 500) -> int:
	return (int(floor(float(maxi(score, 0)) / float(round_to))) + 1) * round_to

# ------------------------------------------------------------------ objectives and lines

func _on_objective_started(id: String) -> void:
	var o: Dictionary = runner.objective(id)
	prompt_shown = ""
	if hud != null:
		hud.prompt("")
		hud.set_objective(runner.title, str(o.get("text", "")))
	if o.has("spawn"):
		player.spawn_position = _spawn(str(o.spawn)).pos
		player.spawn_yaw = _spawn(str(o.spawn)).yaw
	if id == "line":
		line.reset()
	_say_all(o.get("on_start", []), id)

func _on_objective_done(id: String) -> void:
	if sfx != null:
		sfx.play("objective")
	var o: Dictionary = runner.objective(id)
	_say_all(o.get("on_done", []))
	if id == "rail":
		# 6B after the 6A bail texts ("Better."), 6C on a first-try landing ("Clean."): the CRT speaks aloud
		var first_try: Array = def.beats.rail_land_first_try
		if not bool(def.get("toggles", {}).get("first_try_clean", true)):
			first_try = first_try.filter(func(l): return not ("Clean." in str(l[1])))
		_say_all(def.beats.rail_land_after_voice if rail_bailed else first_try)
		voice_heard = true
		face_on = true
		flow.save.set_flag("p1_voice_heard")
		flow.save.set_flag("p1_crt_face")
		_say_all(def.beats.reveal)
		World.crt(dressing, talking == "CRT", face_on)
	if runner.state == "done" and hud != null:
		hud.set_objective(runner.title, "Done. Optional: beat the Zero Score (T resets to the bowl).")

func _on_save(id: String, snap: Dictionary) -> void:
	flow.save.set_mission(id, snap)
	flow.persist()

## Queue lines. Lines tagged with an objective are dropped if that objective is already done when their turn comes
## (a fast player should not hear "Rail. Fifty-fifty." after the 50-50).
## kind: "bark" (dropped when a hesitation text comes in), "deal" (Beat 10, watched for the P.2 trigger), "hesitate".
func _say_all(lines: Array, for_objective := "", kind := "") -> void:
	for l in lines:
		if typeof(l) == TYPE_ARRAY and l.size() >= 2:
			queue.append([str(l[0]), str(l[1]), for_objective, kind])

func _tick_talk(delta: float) -> void:
	if card_left > 0.0:
		card_left -= delta
		if card_left <= 0.0:
			hud.card("")
		return
	if talk_left > 0.0:
		talk_left -= delta
		if talk_left > 0.0:
			return
		talking = ""
		hud.hush()
		World.crt(dressing, false, face_on, blip_left > 0.0)
	while not queue.is_empty() and queue[0].size() > 2 and str(queue[0][2]) != "" and runner.is_done(str(queue[0][2])):
		queue.pop_front()
	if in_cinematic():
		return
	if queue.is_empty():
		return
	var next: Array = queue.pop_front()
	var who: String = next[0]
	# front end: the protagonist's name is the player's chosen character name (Fony by default)
	var pname := Protagonist.current(get_tree())
	var text: String = Protagonist.text(next[1], pname)
	var placeholder := next.size() > 3 and str(next[3]) == "placeholder"
	spoken.append(who + "|" + text)
	if who == "CARD":
		hud.card(text)
		card_left = CARD_S
		sfx.play("card")
		return
	talking = who
	if TEXT_SPEAKERS.has(who):
		_phone_line(who, text, placeholder)
		return
	if act1 != null and act1.active() and act1.handles(who):
		talk_left = act1.show_line(who, text)
		return
	if power != null and power.active() and power.handles(who):
		talk_left = power.show_line(who, text, placeholder)
		return
	if run != null and run.handles(who):
		talk_left = run.show_line(who, text, placeholder)
		return
	talk_left = clampf(1.0 + 0.045 * text.length(), 1.8, 6.0)
	hud.protagonist_tag = pname.to_upper()
	var speaker := Protagonist.speaker(who, pname) if who != "SYSTEM" else ""
	if placeholder:
		speaker = (speaker + " · PLACEHOLDER") if speaker != "" else "PLACEHOLDER"
	var shown := text if who != "MARQUEE" else "ON-SCREEN: " + text
	if placeholder and who != "MARQUEE":
		shown = "PLACEHOLDER — " + shown
	hud.say(speaker, shown)
	if who == "CRT" or who.begins_with("VOICE"):
		World.crt(dressing, true, face_on)
		sfx.play("crt")
	elif who == "FONY":
		sfx.play("fony")
	elif who == "MARQUEE":
		sfx.play("marquee")

## P.1 v2 phone speakers. Texts hold at least 2.5 s (never more than one Zero text every 2.5 s while skating).
func _phone_line(who: String, text: String, placeholder := false) -> void:
	hud.hush()
	var shown := ("PLACEHOLDER — " + text) if placeholder else text
	match who:
		"WAIT":
			talk_left = float(text)
		"TEXT ???":
			hud.say_text(hud.phone_sender, shown, false)
			sfx.play("text_in")
			blip_left = BLIP_S
			talk_left = clampf(0.9 + 0.035 * text.length(), 2.5, 5.0)
		"TEXT FONY":
			hud.say_text(Protagonist.current(get_tree()), shown, true)
			sfx.play("text_out")
			talk_left = 1.6
		"TYPING ???", "TYPING FONY":
			hud.phone_typing_for(float(text))
			talk_left = float(text)
		"DRAFT FONY":
			hud.phone_draft(text)
			talk_left = 0.6
		"PHONE":
			hud.toast(text)
			hud.phone_open()
			talk_left = 1.8
		"ALERT":
			hud.phone_alert(text)
			sfx.play("alert")
			talk_left = 2.6
			if p2_state == "handoff":
				# CINEMATIC P.2 picks up straight from the alert
				_play_cinematic("p2_heat_alert")

func _prompt() -> void:
	var o: Dictionary = runner.current()
	if o.is_empty() or not runner.prompt_due() or not o.has("prompt"):
		if prompt_shown != "":
			prompt_shown = ""
			hud.prompt("")
		return
	if prompt_shown == o.id:
		return
	prompt_shown = o.id
	# P.1 v2: the first time a prompt is due, Zero's hesitation text replaces any queued bark (once per objective)
	if not hesitated.has(o.id) and o.has("hesitate_text"):
		hesitated[o.id] = true
		queue = queue.filter(func(q): return q.size() < 4 or str(q[3]) != "bark")
		var ht: Array = o.get("hesitate_text", [])
		if not ht.is_empty() and typeof(ht[0]) == TYPE_ARRAY and not ht[0].is_empty() and typeof(ht[0][0]) == TYPE_ARRAY:
			ht = ht[0]  # a list of exchanges: the first is the scripted one
		_say_all(ht, str(o.id), "hesitate")
		hud.phone_open()
	var p: Dictionary = o.prompt
	var mark := str(p.get("pad", "")) if InputBindings.using_pad() else str(p.get("kb", ""))
	hud.prompt("%s    %s" % [p.get("verb", ""), mark])
	sfx.play("prompt")

func _free_barks(delta: float) -> void:
	if not contact or not queue.is_empty() or talking != "" or p2_state == "handoff":
		return
	free_bark_clock += delta
	if free_bark_clock < 6.0:
		return
	free_bark_clock = 0.0
	if player.skating and Vector2(player.velocity.x, player.velocity.z).length() > 4.0:
		_say_all(barks.pick("free_skate", _flags()), "", "bark")

func _refresh_hud() -> void:
	if hud == null:
		return
	hud.set_zero(zero_score, best_line)
	hud.set_score(combo.score, combo.meter, combo.multiplier(), combo.top_speed_mult())
	hud.show_combo(true)
	var on_line: bool = (runner.current_id() == "line" or runner.state == "done") and not (act1 != null and act1.active())
	if on_line:
		var marks: Array = []
		for i in line.steps.size():
			marks.append(("[x] " if i < line.at else "[ ] ") + line.steps[i].to_upper())
		hud.set_line("   ".join(marks) + ("   %.0fs" % (line.limit_s - line.elapsed) if line.started() else ""))
	else:
		hud.set_line("")

# ------------------------------------------------------------------ Act I: the deal, the heat alert, the cinematics

func in_cinematic() -> bool:
	return video_cid != "" or (cinematic != null and cinematic.playing)

func _flags() -> Dictionary:
	return {"p1_crt_face": face_on, "p1_contact": contact, "p1_voice_heard": voice_heard}

func _tick_world(delta: float) -> void:
	bb_clock += delta
	World.billboard_tick(dressing, bb_clock)
	if blip_left > 0.0:
		blip_left -= delta
		if talking != "CRT":
			World.crt(dressing, false, face_on, blip_left > 0.0)

func _arm_p2() -> void:
	if p2_state != "" or flow.save.flag("p2_heat_alert_seen"):
		return
	p2_state = "armed"
	p2_clock = 0.0
	idle_clock = 0.0

## Beat 12 (proposed rule, p2_trigger in the mission data): the first beat of the Zero Score, OR timeout_s after the
## deal, OR idle_s standing still, whichever comes first.
func _p2_trigger(delta: float) -> void:
	if deal_state == "queued":
		var left := queue.filter(func(q): return q.size() > 3 and str(q[3]) == "deal").size()
		if left == 0 and talking == "":
			deal_state = "offered"
			_arm_p2()
			if p2_pending_beat:
				_fire_p2("beat")
		return
	if p2_state != "armed":
		return
	var trig: Dictionary = def.get("p2_trigger", {})
	p2_clock += delta
	var flat_v := Vector2(player.velocity.x, player.velocity.z).length()
	idle_clock = idle_clock + delta if flat_v < IDLE_SPEED and player.grind == null and player.ramp_mode == "" else 0.0
	if not nudged and p2_clock >= float(trig.get("nudge_s", 45.0)) and not flow.save.flag("p1_zero_beaten"):
		nudged = true
		_say_all(def.beats.get("deal_nudge", []))
	if p2_clock >= float(trig.get("timeout_s", 90.0)):
		_fire_p2("timeout")
	elif idle_clock >= float(trig.get("idle_s", 15.0)):
		_fire_p2("idle")

func _fire_p2(reason: String) -> void:
	if p2_state == "handoff" or p2_state == "cinematic" or p2_state == "done" or flow.save.flag("p2_heat_alert_seen"):
		return
	if deal_state == "queued":
		# the deal is the hook for P.2-P.4: let him hear all of it, then the alert
		p2_pending_beat = true
		return
	p2_state = "handoff"
	p2_reason = reason
	# the alert takes over his phone mid-draft: queued chatter goes, the draft is wiped
	queue = queue.filter(func(q): return q.size() < 4 or (str(q[3]) != "bark" and str(q[3]) != "deal"))
	_say_all(def.beats.get("heat_alert_handoff", []), "", "handoff")

func _drain_video() -> bool:
	if video_cid == "":
		return false
	var st := "missing"
	if video != null and video.has_method("take_if_done"):
		st = str(video.call("take_if_done"))
	if st == "":
		return true
	var cid := video_cid
	video_cid = ""
	if st == "ended" and cinematic != null:
		cinematic.land(cid)
	elif cinematic != null:
		cinematic.play(cid)
	return false

## Pause-menu jump. Same chapters as ?chapter= on the URL.
func goto_chapter(id: String) -> void:
	if not active or not Chapters.has_id(id):
		return
	if video != null and video.has_method("cancel"):
		video.call("cancel")
	video_cid = ""
	if cinematic != null:
		cinematic.playing = false
	if run != null and run.has_method("teardown") and run.state != "":
		run.teardown()
	if power != null and power.has_method("teardown") and power.state != "":
		power.teardown()
	if act1 != null and act1.scene != "":
		act1.teardown_props()
		act1.scene = ""
		act1.state = ""
	queue.clear()
	card_left = 0.0
	if hud != null:
		hud.hush()
		if hud.card_panel != null:
			hud.card_panel.visible = false
	if id == "p1":
		phase = "p1"
		p2_state = ""
		deal_state = ""
		_teleport("yard")
		contact = true
		flow.save.set_flag("p1_contact")
		runner.start()
		var now: Dictionary = runner.current()
		hud.set_objective(runner.title, str(now.get("text", "Practice Run")))
	elif id == "p2":
		_start_run("")
	elif id == "p3":
		_start_power()
	else:
		for f in ["story_started", "p1_contact", "p1_deal_offered", "p2_heat_alert_seen", "p3_flagged_seen", "p2_run_started", "p2_run_done", "p3_power_started", "p3_power_done", "p4_zero_seen", "zero_named"]:
			flow.save.set_flag(f)
		for s in act1.order():
			flow.save.set_flag(str(act1.sdef(str(s)).get("flag", "")), false)
		act1.mark_before(id)
		p2_state = "done"
		_start_act1(true)
	_refresh_hud()

func _make_marker() -> void:
	marker = MeshInstance3D.new()
	marker.name = "NextObjective"
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.18
	mesh.bottom_radius = 0.18
	mesh.height = 3.2
	marker.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.78, 1.0, 0.23, 0.85)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	marker.material_override = mat
	var tag := Label3D.new()
	tag.text = "NEXT"
	tag.font_size = 48
	tag.position = Vector3(0, 2.0, 0)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.modulate = Color("d6ff4a")
	tag.outline_modulate = Color(0, 0, 0)
	tag.outline_size = 8
	marker.add_child(tag)
	marker.visible = false
	if main != null and main.get("world_sim") != null:
		main.world_sim.add_child(marker)

func _marker_tick() -> void:
	if marker == null:
		return
	var at := Vector3(0, 9999, 0)
	if in_cinematic() or phase == "slice_end":
		marker.visible = false
		return
	if run != null and run.active():
		marker.visible = false
		return
	if power != null and power.active():
		at = power.marker_at()
	elif act1 != null and act1.active():
		at = act1.marker_at()
	elif runner != null and str(runner.state) == "active":
		var o: Dictionary = runner.current()
		var s := _spawn(str(o.get("spawn", "yard")))
		at = s.pos + Vector3(0, 1.8, 0)
	marker.visible = at.y < 500.0
	if marker.visible:
		marker.global_position = at

## Starts a Prologue cinematic (input locked, letterbox, cinematic camera).
## A hosted URL in cinematic_videos.json plays first. A missing file falls through to the caption cutscene.
func _play_cinematic(cid: String) -> bool:
	if cinematic == null:
		return false
	if hud != null:
		hud.prompt("")
	prompt_shown = ""
	if video != null and video.has_method("try_begin") and bool(video.call("try_begin", cid)):
		video_cid = cid
		phase = {"p2_heat_alert": "p2_alert", "p3_flagged": "p3_flagged", "p4_zero": "p4_zero"}.get(cid, cid)
		p2_state = "cinematic"
		return true
	var ok: bool = cinematic.play(cid)
	if ok:
		phase = {"p2_heat_alert": "p2_alert", "p3_flagged": "p3_flagged", "p4_zero": "p4_zero"}.get(cid, cid)
		p2_state = "cinematic"
	return ok

func _on_cinematic_done(cid: String, _skipped: bool) -> void:
	if cid == "p2_heat_alert":
		_play_cinematic("p3_flagged")
	elif cid == "p3_flagged":
		p2_state = "done"
		# "Push.": MISSION P.2 Run starts straight from the net
		_start_run("")
	elif cid == "p4_zero":
		p2_state = "done"
		# the title card has played: Act I 1.1 Fine Print starts in the lit arcade
		_start_act1(true)

## MISSION P.2 Run (Act I M3).
func _start_run(from: String) -> void:
	phase = "p2_run"
	p2_state = "done"
	if cinematic != null:
		cinematic.clear_drone()
		cinematic.set_billboard("postponed")
	queue = queue.filter(func(q): return q.size() < 4 or str(q[3]) != "bark")
	hud.prompt("")
	prompt_shown = ""
	if power != null and power.state != "":
		# a replay after the slice: out of the dark arcade, the Yard's dawn back on
		power.teardown()
	run.start(from)
	P3Power.prefetch(main)
	if autopilot != null:
		# review aid: the demo keeps going through the chase (caught once at the fork, then the dock route)
		run.start_pilot(OS.get_environment("AU_RUN_ROUTE") if OS.get_environment("AU_RUN_ROUTE") != "" else "dock", true)

func _on_run_finished(_ms: int) -> void:
	_start_power()

## MISSION P.3 Power On (Act I M4): through the side door into the dark arcade.
func _start_power() -> void:
	phase = "p3_power"
	p2_state = "done"
	if run != null:
		run.teardown()
	if cinematic != null:
		cinematic.clear_drone()
	hud.prompt("")
	prompt_shown = ""
	if flow.save.flag("p3_power_done"):
		# a replay after the slice: the fuses go back where they were
		var pr: Dictionary = flow.save.mission(P3Power.ID)
		pr["done"] = []
		pr["checkpoint"] = ""
	power.start()
	if autopilot != null:
		power.start_pilot(OS.get_environment("AU_P3_FOUND") != "")

func _on_power_finished() -> void:
	# the breaker is thrown: CINEMATIC P.4 Zero
	_play_cinematic("p4_zero")

# ---- CINEMATIC P.4 hooks (cinematic.gd "HOST" ops and end_state)
func p4_power() -> void:
	if power != null:
		power.light_up()

func p4_zero(stage: String) -> void:
	if power != null:
		power.zero_stage(stage)

func p4_header() -> void:
	if hud != null:
		hud.phone_header("ZERO", "")
		flow.save.set_flag("zero_named")

## A skipped (or reloaded) P.4 still lands here: power on, Zero awake on the bench, the thread header reads ZERO.
func p4_end_state() -> void:
	p4_power()
	p4_zero("awake")
	p4_header()

func hides_prompts() -> bool:
	return active and (in_cinematic() or (run != null and run.hides_prompts()) or (power != null and power.active() and power.hides_prompts()) or (act1 != null and act1.active() and act1.hides_prompts()))

# ---- Act I scenes (act1.gd)
## After P.4 (or a reload past it): the first unfinished Act I scene that is built, or the slice end.
func _start_act1(fresh: bool) -> void:
	p2_state = "done"
	var nxt: String = act1.next_scene() if act1 != null else ""
	if nxt != "" and act1.def.get("built", []).has(nxt):
		if not fresh:
			_say_all([["SYSTEM", "Loaded. Act I %s." % nxt]])
		act1.start(nxt)
		return
	_slice_end(fresh)

func _on_act1_finished() -> void:
	_slice_end(true)

func a1_hook(name: String) -> void:
	if act1 != null:
		act1.hook(name)

## Cinematic end states (a skip still lands them).
func a1_end_plan() -> void:
	a1_hook("bailey")

func a1_end_night() -> void:
	pass

func a1_end_benefactor() -> void:
	a1_hook("broadcast")
	a1_hook("halo")

func a1_end_thermostat() -> void:
	a1_hook("thermostat")

func a1_end_lights() -> void:
	a1_hook("thermostat_down")
	a1_hook("capsule_away")

func a1_end_rain() -> void:
	a1_hook("rain")
	a1_hook("the_yard")

func _refresh_run_hud() -> void:
	pass

## The end of the playable slice (for now): P.2 Run is milestone M3. The card says so, the drone goes, and the Yard
## stays open for the line.
func _slice_end(show_card: bool) -> void:
	phase = "slice_end"
	p2_state = "done"
	var se: Dictionary = cinematic.defs.get("slice_end", {}) if cinematic != null else {}
	if cinematic != null:
		cinematic.set_billboard("postponed")
		cinematic.drone_do("leave")
	var nxt: String = act1.next_scene() if act1 != null else ""
	var nxt_title: String = ("ACT I · " + str(act1.sdef(nxt).get("title", nxt))) if nxt != "" else str(se.get("next_after_slice", ""))
	if show_card:
		_say_all([["CARD", str(se.get("card", "END OF THE PLAYABLE PROLOGUE")).replace("{next}", nxt_title)]])
		card_left = 0.0
	_say_all(se.get("system", []))
	if hud != null:
		hud.set_objective(runner.title, str(se.get("objective", "Prologue complete. T runs P.2 again.")).replace("{next}", nxt_title))
	flow.save.story["prologue"] = "slice_end"
	flow.persist()

# ------------------------------------------------------------------ helpers

func _spawn(key: String) -> Dictionary:
	var s: Array = def.get("spawns", {}).get(key, [-42.0, 0.5, 2.0, 1.05])
	return {"pos": Vector3(s[0], s[1], s[2]), "yaw": float(s[3])}

func _teleport(key: String) -> void:
	var s := _spawn(key)
	player.spawn_position = s.pos
	player.spawn_yaw = s.yaw
	player.respawn()
	# heading = body yaw + camera yaw (camera_yaw is relative to the body); keep the body's and zero the camera's
	player.camera_yaw = 0.0
	if player.rig != null and player.rig.has_method("face_world"):
		player.rig.face_world(s.yaw)
	player.skating = true
	player.trick = ""
	player.bail_time = 0.0
	player.update_board()

func _hide_free_roam(hide: bool) -> void:
	if main.hint_label != null:
		main.hint_label.visible = not hide
	# Zero is not awake yet in the Prologue: the old block Zero in the Resistance rooms steps out of story mode
	var npc = main.world_sim.get_node_or_null("NPCZero")
	if npc != null:
		npc.visible = not hide
		if hide and npc.is_in_group("interactable"):
			npc.remove_from_group("interactable")
			npc_hidden.append(npc)
		elif not hide and npc_hidden.has(npc):
			npc.add_to_group("interactable")
			npc_hidden.erase(npc)

static func _fill(lines: Array, values: Dictionary) -> Array:
	var out: Array = []
	for l in lines:
		var t := str(l[1])
		for k in values:
			t = t.replace("{" + k + "}", str(values[k]))
		out.append([str(l[0]), t])
	return out

static func _words(n: int) -> String:
	var ones := ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve",
		"thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"]
	var tens := ["", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety"]
	if n < 0 or n >= 100:
		return str(n)
	if n < 20:
		return ones[n]
	return tens[n / 10] + ("" if n % 10 == 0 else "-" + ones[n % 10])

func _publish() -> void:
	if not OS.has_feature("web"):
		return
	var js := "window.AU_STORY={active:true,objective:'%s',state:'%s',score:%d,meter:%s,mult:%d,zero:%d,best:%d,line:%d,talk:'%s',prompt:%s,lines:%d,phase:'%s',p2:'%s',cine:'%s',deal:'%s',texts:%d,pilot:'%s'};" % [
		runner.current_id(), runner.state, combo.score, snapped(combo.meter, 0.01), combo.multiplier(), zero_score, best_line,
		line.at, talking.replace("'", ""), "true" if prompt_shown != "" else "false", spoken.size(),
		phase, p2_state, (cinematic.id if cinematic != null and cinematic.playing else ""), deal_state, hud.phone_log.size() if hud != null else 0,
		(str(autopilot.legs[mini(autopilot.leg, autopilot.legs.size() - 1)].name) + ("/done" if autopilot.finished else "")) if autopilot != null else ""]
	JavaScriptBridge.eval(js, true)
	if power != null:
		var last_line: String = str(spoken[-1]).left(48).replace("'", "").replace("\\", "") if not spoken.is_empty() else ""
		JavaScriptBridge.eval("window.AU_P3={state:'%s',fuses:%d,sweep:%.2f,fails:%d,reach:'%s',log:%d,lit:%s,zero:'%s',header:'%s',last:'%s'};" % [power.state, power.fuses.size(), power.sweep, power.fails, power.in_reach() if power.active() else "", power.log.size(), "true" if power.lit != null else "false", power.zero.current if power.zero != null else "off", hud.phone_sender.replace("'", "") if hud != null else "", last_line.replace("\n", " ")], true)
	if act1 != null:
		var ll: String = str(spoken[-1]).left(48).replace("'", "").replace("\\", "").replace("\n", " ") if not spoken.is_empty() else ""
		JavaScriptBridge.eval("window.AU_A1={scene:'%s',step:%d,do:'%s',state:'%s',goals:%d,left:%d,bags:%d,delivered:%d,signal:%d,watch:%.2f,spotted:%d,vision:%s,used:%s,score:%d,waiting:%s,log:%d,last:'%s'};" % [
			act1.scene, act1.step_i, str(act1.step.get("do", "")), act1.state, act1.done_goals.size(), act1.required_left() if str(act1.step.get("do", "")) == "goals" else 0,
			act1.bags, act1.delivered, int(flow.save.story.get("signal", 0)), act1.watch, act1.spotted, "true" if act1.vision else "false", "true" if act1.vision_used else "false", act1.score, "true" if act1.waiting else "false", act1.log.size(), ll], true)
	if run != null:
		var r := "window.AU_RUN={state:'%s',checkpoint:'%s',time:%.2f,fails:%d,routes:'%s',drones:%d,near:%.1f,log:%d,pilot:'%s'};" % [
			run.state, run.checkpoint, run.clock, run.fails, ",".join(run.routes.keys()),
			run.chase.active_count() if run.chase != null else 0, minf(999.0, run.chase.nearest_distance()) if run.chase != null else 999.0,
			run.log.size(), ("%d%s" % [run.pilot.leg, "/done" if run.pilot.finished else ""]) if not run.pilot.is_empty() else ""]
		JavaScriptBridge.eval(r, true)
