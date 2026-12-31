extends Node

var prefix := ""
var tick := 0
var last_frame := InputFrame.new()

func capture() -> InputFrame:
	tick += 1
	var frame := InputFrame.new()
	frame.tick = tick
	frame.move_x = Input.get_axis(prefix + "move_left", prefix + "move_right")
	frame.jump = Input.is_action_just_pressed(prefix + "jump")
	frame.down = Input.is_action_just_pressed(prefix + "move_down")
	frame.jump_held = Input.is_action_pressed(prefix + "jump")
	last_frame = frame
	return frame

func _physics_process(delta: float) -> void:
	capture().apply_movement(get_parent(), delta)
