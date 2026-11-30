extends Node
var player
var dressing
var sfx
var power
var cues := {}
var anim_pose := ""

func play(cue: String) -> void:
	cues[cue] = true
