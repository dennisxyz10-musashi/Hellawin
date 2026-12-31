class_name InputFrame
extends RefCounted

var tick := 0
var move_x := 0.0
var jump := false
var down := false
var jump_held := false
var aim := Vector2.RIGHT
var attack := false
var cycle_hero := false
var skills := 0
var training_hit := false

func has_skill(slot: int) -> bool:
	return (skills & (1 << slot)) != 0

func set_skill(slot: int, pressed: bool) -> void:
	if pressed:
		skills |= (1 << slot)
	else:
		skills &= ~(1 << slot)

func to_dict() -> Dictionary:
	return {
		"t": tick,
		"x": clampf(move_x, -1.0, 1.0),
		"j": jump,
		"d": down,
		"h": jump_held,
		"a": aim.normalized() if not aim.is_zero_approx() else Vector2.RIGHT,
		"f": attack,
		"c": cycle_hero,
		"s": skills & 7,
		"r": training_hit,
	}

static func from_dict(data: Dictionary) -> InputFrame:
	var frame := InputFrame.new()
	frame.tick = maxi(0, int(data.get("t", 0)))
	frame.move_x = clampf(float(data.get("x", 0.0)), -1.0, 1.0)
	frame.jump = bool(data.get("j", false))
	frame.down = bool(data.get("d", false))
	frame.jump_held = bool(data.get("h", false))
	var raw_aim: Variant = data.get("a", Vector2.RIGHT)
	if raw_aim is Vector2 and not raw_aim.is_zero_approx():
		frame.aim = raw_aim.normalized()
	else:
		frame.aim = Vector2.RIGHT
	frame.attack = bool(data.get("f", false))
	frame.cycle_hero = bool(data.get("c", false))
	frame.skills = int(data.get("s", 0)) & 7
	frame.training_hit = bool(data.get("r", false))
	return frame

func apply_movement(body: Node, delta: float) -> void:
	body.step_movement(delta, move_x, jump, down, jump_held)

func apply_combat(combat: Node2D) -> void:
	combat.command(aim, attack, cycle_hero)
	var skill_node := combat.get_node("Skills")
	for slot in 3:
		if has_skill(slot):
			skill_node.request_cast(slot, aim)
	if training_hit:
		skill_node.simulate_hit()
