extends RefCounted

enum Step { FREE_SKATE, PUSH, OLLIE, GATE, GLASS, COMPLETE }
const Plan = preload("res://city_plan.gd")
const YARD := Plan.YARD_START
const GATE := Plan.SOUTH_GATE
const GLASS := Plan.GLASS_ENTRY
var step := Step.FREE_SKATE
var checkpoint := YARD

func start(rider) -> void:
	step = Step.PUSH
	checkpoint = YARD
	recover(rider)

func recover(rider) -> void:
	rider.reset(checkpoint)
	rider.heading = PI * 0.5 if checkpoint == GLASS else 0.0
	rider._last_floor = checkpoint

func update(rider) -> void:
	match step:
		Step.PUSH:
			if rider.speed > 2.0 and rider.position.distance_to(YARD) > 3.0:
				step = Step.OLLIE
		Step.OLLIE:
			if rider.action == "Ollie landed":
				step = Step.GATE
		Step.GATE:
			if rider.position.distance_to(GATE) < 8.0:
				checkpoint = GATE
				step = Step.GLASS
		Step.GLASS:
			if rider.position.distance_to(GLASS) < 8.0:
				checkpoint = GLASS
				step = Step.COMPLETE

func prompt(rider) -> String:
	match step:
		Step.FREE_SKATE: return "Enter / Start   Dawn practice"
		Step.PUSH: return "Five days. Push off down the Yard.   W / RT"
		Step.OLLIE: return "Hold and release Space / A to land an ollie."
		Step.GATE: return "Follow Rust Avenue to the south gate   %d m" % rider.position.distance_to(GATE)
		Step.GLASS: return "Follow the street east to Glass Row   %d m" % rider.position.distance_to(GLASS)
	return "Glass Row reached. Enter / Start to practice again."
