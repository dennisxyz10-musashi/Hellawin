extends AnimatableBody2D

@export var travel: Vector2
@export_range(0.5, 30, 0.1, "suffix:s") var period := 4.0
@onready var start := position
var elapsed := 0.0

func _physics_process(delta: float) -> void:
	elapsed = fmod(elapsed + delta, period)
	position = start + travel * (0.5 - 0.5 * cos(TAU * elapsed / period))
