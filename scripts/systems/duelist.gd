extends "res://scripts/systems/movement.gd"

var hp: int:
	get:
		return $Combat/Skills.hp
var max_hp: int:
	get:
		return $Combat/Skills.maximum
var stun := 0.0
var weakened := 0.0
var reduction := 0.0
var snare := 0.0
var anchor := 0.0
var radius := 0.0
var pull_time := 0.0
var goal := Vector2.ZERO
var pull_speed := 0.0
var bleed: AbilityDefinition
var bleed_hit: Callable
var ticks := 0
var next_tick := 0.0
var active := false

func can_act() -> bool:
	return active and hp > 0 and stun <= 0

func take_damage(amount: int, magic := false, pierce := 0.0) -> int:
	if not active:
		return 0
	var before := hp
	$Combat/Skills.receive_damage(amount,magic,pierce)
	return before - hp

func restrain(duration: float, distance: float) -> void:
	snare = duration
	anchor = position.x
	radius = distance

func pull(point: Vector2, speed: float, duration: float) -> void:
	goal = point
	pull_speed = speed
	pull_time = duration

func bleed_from(skill: AbilityDefinition, hit: Callable) -> void:
	bleed_hit = hit
	bleed = skill
	ticks = skill.bleed_ticks
	next_tick = skill.interval

func step_movement(delta: float, axis: float, jump: bool, down: bool, held: bool) -> void:
	if not active:
		return
	weakened = maxf(0,weakened-delta)
	stun = maxf(0,stun-delta)
	snare = maxf(0,snare-delta)
	if ticks > 0:
		next_tick -= delta
		if next_tick <= 0:
			next_tick += bleed.interval
			ticks -= 1
			if bleed_hit.is_valid():
				bleed_hit.call(self,bleed.periodic_damage)
				# Um golpe fatal retira o corpo da física no meio deste passo.
				if not active or hp<=0:
					return
	if pull_time > 0:
		drop_pending = 0.0
		jump_pending = 0.0
		pull_time -= delta
		edge_time = 0.0
		velocity = (goal-position).limit_length(pull_speed*delta)/delta
		move_and_slide()
		return
	if stun > 0:
		jump_pending = 0.0
		velocity.x = 0
		if not dash.is_zero_approx():
			$Combat/Skills._end_rush()
		axis = 0
		jump = false
		down = false
		held = false
	super.step_movement(delta,axis,jump,down,held)

func constrain_motion(delta: float) -> void:
	if snare > 0:
		var next := clampf(position.x+velocity.x*delta,anchor-radius,anchor+radius)
		velocity.x = (next-position.x)/delta
