extends CharacterBody2D

@export var profile: MovementProfile
var ignored_floor: PhysicsBody2D
var speed_factor := 1.0
var wings := 0.0
var walk_bonus := 0.0
var flight := Vector2.ZERO
var dash := Vector2.ZERO
var rooted := 0.0

func step_movement(delta: float, axis: float, jump: bool, down: bool, held: bool) -> void:
	var control := 1.0 if is_on_floor() else profile.air_control*(1.0+wings)
	var ground_bonus := 1.0 + walk_bonus if is_on_floor() and not jump else 1.0
	velocity.x = move_toward(velocity.x, axis * profile.speed * speed_factor * ground_bonus,
		profile.acceleration * control * speed_factor * delta)
	velocity.y = minf(velocity.y + profile.gravity * delta, profile.fall_limit)
	if held and not down and profile.glide_limit > 0.0:
		velocity.y = minf(velocity.y, profile.glide_limit*(1.0-wings))
	if is_on_floor() and rooted <= 0:
		if down:
			_drop_through()
		elif jump:
			velocity.x = clampf(velocity.x,-profile.speed*speed_factor,profile.speed*speed_factor)
			velocity.y = -profile.jump_speed
			for i in get_slide_collision_count():
				var contact := get_slide_collision(i)
				var floor_body := contact.get_collider()
				if contact.get_normal().y < -0.9 and floor_body.has_meta("jump_height"):
					velocity.y = -sqrt(2.0 * profile.gravity * float(floor_body.get_meta("jump_height")))
	if not dash.is_zero_approx():
		velocity = dash
	if not flight.is_zero_approx() and (not has_method("can_act") or call("can_act")):
		velocity = flight
	if rooted > 0:
		rooted = maxf(0, rooted - delta)
		velocity = Vector2(0, maxf(0, velocity.y))
	constrain_motion(delta)
	move_and_slide()

	# Reativar apenas quando o corpo inteiro tiver passado pela superfície.
	if is_instance_valid(ignored_floor):
		var top: float = $CollisionShape2D.global_position.y - $CollisionShape2D.shape.size.y / 2.0
		if top > ignored_floor.global_position.y:
			remove_collision_exception_with(ignored_floor)
			ignored_floor = null

func constrain_motion(_delta: float) -> void:
	pass

func _drop_through() -> void:
	for index in get_slide_collision_count():
		var contact := get_slide_collision(index)
		var body := contact.get_collider() as PhysicsBody2D
		if body and body.is_in_group("one_way") and contact.get_normal().dot(up_direction) > 0.9:
			ignored_floor = body
			add_collision_exception_with(body)
			return
