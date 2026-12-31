extends CharacterBody2D

signal health_changed(current: int, maximum: int, damage: int)
@export_range(1, 10000) var max_hp := 400
@export_range(0.1, 10, 0.1, "suffix:s") var reset_delay := 1.5
var hp: int
@export var gravity := 1800.0
var stun := 0.0
var snare := 0.0
var snare_origin := 0.0
var snare_radius := 0.0
var slow_time := 0.0
var slow_amount := 0.0
var walk_speed := 0.0

func apply_slow(duration: float, fraction: float) -> void:
	slow_time = maxf(slow_time, duration)
	slow_amount = maxf(slow_amount, clampf(fraction, 0.0, 0.9))

func restrain(duration: float, radius: float) -> void:
	snare = duration
	snare_origin = global_position.x
	snare_radius = radius
var weakened := 0.0
var reduction := 0.0
var pull_time := 0.0
var pull_to := Vector2.ZERO
var pull_speed := 0.0
var bleed: AbilityDefinition
var bleed_hit: Callable
var ticks := 0
var next_tick := 0.0

func pull(point: Vector2, speed: float, duration: float) -> void:
	pull_to = point
	pull_time = duration
	pull_speed = speed

func bleed_from(skill: AbilityDefinition, hit: Callable) -> void:
	bleed_hit = hit
	bleed = skill
	ticks = skill.bleed_ticks
	next_tick = skill.interval

func outgoing(amount: int) -> int:
	if hp <= 0 or stun > 0.0:
		return 0
	return roundi(amount * (1.0 - reduction)) if weakened > 0 else amount

func _physics_process(delta: float) -> void:
	stun = maxf(0, stun - delta)
	weakened = maxf(0, weakened - delta)
	snare = maxf(0, snare - delta)
	slow_time = maxf(0, slow_time - delta)
	if slow_time <= 0.0:
		slow_amount = 0.0
	move_unit(delta)
	if ticks > 0 and hp > 0:
		next_tick -= delta
		if next_tick <= 0:
			ticks -= 1
			next_tick += bleed.interval
			if bleed_hit.is_valid():
				bleed_hit.call(self,bleed.periodic_damage)

func move_unit(delta: float) -> void:
	velocity.x = walk_speed * (1.0 - slow_amount) if stun <= 0 else 0.0
	if snare > 0:
		var offset_x := global_position.x - snare_origin
		var next_x := clampf(offset_x + velocity.x * delta, -snare_radius, snare_radius)
		velocity.x = (next_x - offset_x) / delta
	velocity.y += gravity * delta
	if pull_time > 0.0:
		var offset := pull_to - global_position
		velocity = offset.limit_length(pull_speed * delta) / delta
		pull_time -= delta
	move_and_slide()

func _ready() -> void:
	reset()

func reset() -> void:
	ticks = 0
	stun = 0
	snare = 0
	slow_time = 0
	slow_amount = 0
	walk_speed = 0
	weakened = 0
	pull_time = 0
	hp = max_hp
	health_changed.emit(hp, max_hp, 0)

func take_damage(amount: int) -> int:
	if hp <= 0 or amount <= 0:
		return 0
	var lost := mini(hp, amount)
	hp -= lost
	DamageNumber.pop(get_parent(), global_position, lost, Color("ffdf73"))
	health_changed.emit(hp, max_hp, lost)
	if hp == 0:
		defeated()
	return lost

func defeated() -> void:
	get_tree().create_timer(reset_delay).timeout.connect(reset)
