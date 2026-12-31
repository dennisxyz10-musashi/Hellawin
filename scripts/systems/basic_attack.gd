extends Node2D

signal selected(definition: HeroDefinition)
signal recovery(seconds: float)

@export var roster: Array[HeroDefinition]
var index := 0
var remaining := 0.0
var aim := Vector2.RIGHT
var definition: HeroDefinition:
	get:
		return roster[index]

func _ready() -> void:
	_select(0)

func _select(slot: int) -> void:
	index = slot
	get_parent().profile = definition.movement
	$Skills.equip(definition)
	selected.emit(definition)

func _physics_process(delta: float) -> void:
	if remaining > 0.0:
		remaining = maxf(remaining - delta, 0.0)
		recovery.emit(remaining)

func command(direction: Vector2, fire: bool, cycle: bool) -> void:
	if cycle and not get_parent().is_in_group("duelists"):
		_select((index + 1) % roster.size())
	aim = direction.normalized()
	queue_redraw()
	if not fire or remaining > 0.0 or aim.is_zero_approx():
		return
	remaining = definition.cooldown / $Skills.attack_rate()
	recovery.emit(remaining)
	var strike := preload("res://scripts/systems/strike.gd").new()
	get_parent().get_parent().add_child(strike)
	strike.launch(get_parent(), aim, definition, $Skills.basic_impact())

func _draw() -> void:
	draw_line(aim * 26, aim * 41, Color.WHITE, 2.0)
	draw_circle(aim * 45, 3.0, definition.color)
