extends RefCounted
## V8: a Signal reading, portraits only where art already exists, and a lime frame on an unlock card.

const Hud = preload("res://scripts/story/story_hud.gd")

var t: Node

func run(host: Node) -> void:
	t = host
	var hud := Hud.new()
	t.add_child(hud)
	await t.get_tree().process_frame
	hud.set_signal(0)
	t.expect(not hud.signal_row.visible, "signal: hidden at zero")
	hud.set_signal(6)
	t.expect(hud.signal_row.visible and hud.signal_label.text == "SIGNAL 6" and hud.signal_fill.size.x == 60.0, "signal: the count and one pip per point")
	hud.set_signal(20)
	t.expect(hud.signal_label.text == "SIGNAL 20" and hud.signal_fill.size.x == 120.0, "signal: the number keeps growing after the bar stops")
	hud.say("FONY", "It's all I've got.")
	t.expect(not hud.talk_portrait.visible and hud.speaker_label.text == "FONY", "portrait: Fony stays a name")
	hud.say("ZERO", "Hi. I'm Zero.")
	t.expect(hud.talk_portrait.visible and hud.talk_portrait.texture != null, "portrait: Zero uses the shipped face")
	hud.say("NANA INES", "You brought me a television.")
	t.expect(hud.talk_portrait.visible, "portrait: Nana's chip is the placeholder, not a new face")
	var px: Color = hud.talk_portrait.texture.get_image().get_pixel(4, 22)
	t.expect(px.r < 0.25, "portrait: Nana's chip keeps the toolbelt stripe")
	hud.card("ZERO VISION UNLOCKED\n\nRaise your phone to see what Zero sees.")
	var unlock := hud.card_panel.get_theme_stylebox("panel") as StyleBoxFlat
	t.expect(hud.card_label.text.begins_with("ZERO VISION UNLOCKED") and unlock.border_color.g > 0.8, "card: an unlock keeps its words and takes a lime frame")
	hud.card("ACT I: RUST & SIGNAL\n\n1.1 FINE PRINT")
	var mission := hud.card_panel.get_theme_stylebox("panel") as StyleBoxFlat
	t.expect(mission.border_color.r > mission.border_color.g, "card: a mission card keeps the paper frame")
	hud.queue_free()
