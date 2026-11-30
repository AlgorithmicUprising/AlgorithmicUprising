extends RefCounted
## V3: the dusk machines use the game's toon shader. Shapes stay the ones already written down.
## Welfare: white, round, blue smile, a hatch, a net. Warden: grey box, one red eye. Cold Row has no separate sheet.

const World = preload("res://scripts/story/story_world.gd")

var t: Node

func run(host: Node) -> void:
	t = host
	var root := Node3D.new()
	t.add_child(root)
	var welfare := World.welfare_drone(root)
	var body := welfare.get_node("Body") as MeshInstance3D
	t.expect(body.material_override is ShaderMaterial, "welfare: the body is toon, not a flat material")
	t.expect(welfare.get_node_or_null("Hatch") != null, "welfare: the net hatch is on the belly")
	t.expect(welfare.get_node("Smiley").text.find("•") >= 0, "welfare: the blue smiley stays")
	t.expect(not welfare.get_node("Net").visible and not welfare.get_node("ScanBeam").visible, "welfare: net and beam start folded")
	World.drone_scan(welfare, true)
	t.expect(welfare.get_node("ScanBeam").visible, "welfare: the scan beam still switches on")
	var warden := World.enforcement_drone(root)
	var wbody := warden.get_node("Body") as MeshInstance3D
	t.expect(warden.name == "EnforcementDrone" and wbody.material_override is ShaderMaterial, "warden: a toon box")
	t.expect(warden.get_node("Eye").modulate.r > 0.8 and warden.get_node_or_null("Smiley") == null, "warden: one red eye, no smile")
	var sec := World.security_drone(root)
	t.expect(sec.name == "SecurityDrone" and sec.get_node_or_null("Eye") != null and sec.get_node_or_null("Net") != null, "cold row: no separate sheet, so the security drone is the Warden box")
	root.queue_free()
