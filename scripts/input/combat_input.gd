extends Node

var mouse_active := false
var pointer := Vector2.ZERO
var direction := Vector2.RIGHT
var prefix := ""
var tick := 0
var last_frame := InputFrame.new()

func _input(event: InputEvent) -> void:
	if not prefix.begins_with("pad") and (event is InputEventMouseMotion or event is InputEventMouseButton):
		mouse_active = true
		pointer = event.position

func capture(combat: Node2D) -> InputFrame:
	tick += 1
	var stick := Input.get_vector(prefix + "aim_left", prefix + "aim_right", prefix + "aim_up", prefix + "aim_down")
	if not stick.is_zero_approx():
		mouse_active = false
		direction = stick.normalized()
	elif mouse_active:
		var offset: Vector2 = combat.get_global_transform_with_canvas().affine_inverse() * pointer
		if not offset.is_zero_approx():
			direction = offset.normalized()
	var frame := InputFrame.new()
	frame.tick = tick
	frame.aim = direction
	frame.attack = Input.is_action_pressed(prefix + "attack")
	frame.cycle_hero = Input.is_action_just_pressed(prefix + "next_hero")
	for slot in 3:
		frame.set_skill(slot, Input.is_action_just_pressed(prefix + ["skill_a", "skill_b", "ultimate"][slot]))
	frame.training_hit = prefix.is_empty() and Input.is_action_just_pressed("training_hit")
	last_frame = frame
	return frame

func _physics_process(_delta: float) -> void:
	var combat := get_parent() as Node2D
	if combat.get_parent().has_method("can_act") and not combat.get_parent().can_act():
		return
	capture(combat).apply_combat(combat)
