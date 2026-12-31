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
	if get_parent().is_in_group("no_reticle"):
		return
	var target_pos := aim * 64.0
	var inp := get_node_or_null("Input")
	if inp and inp.mouse_active:
		target_pos = get_local_mouse_position()
	var c: Color = definition.color
	draw_arc(target_pos, 9.0, 0.0, TAU, 20, Color("100d22"), 3.5)
	draw_arc(target_pos, 9.0, 0.0, TAU, 20, c, 1.8)
	for dir in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		draw_line(target_pos + dir * 5.0, target_pos + dir * 13.0, Color("100d22"), 3.0)
		draw_line(target_pos + dir * 5.0, target_pos + dir * 13.0, Color.WHITE, 1.5)
	draw_circle(target_pos, 2.0, Color.WHITE)
