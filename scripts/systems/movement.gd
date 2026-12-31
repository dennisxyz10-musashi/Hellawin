extends CharacterBody2D

@export var profile: MovementProfile
var ignored_floor: PhysicsBody2D
var speed_factor := 1.0
var wings := 0.0
var walk_bonus := 0.0
var flight := Vector2.ZERO
var dash := Vector2.ZERO
var rooted := 0.0
var lifting := false
var jump_pending := 0.0
var lift_top := INF
var lift_speed := 0.0

func step_movement(delta: float, axis: float, jump: bool, down: bool, held: bool) -> void:
	# Aceita o toque logo antes de pousar, sem permitir saltos extras no ar.
	jump_pending = maxf(0.0,jump_pending-delta)
	if down or rooted>0 or not flight.is_zero_approx() or not dash.is_zero_approx():
		jump_pending = 0.0
	elif jump and velocity.y>0 and not is_on_floor():
		jump_pending = profile.jump_buffer
	if is_on_floor() and jump_pending>0:
		jump = true
		jump_pending = 0.0
	var control := 1.0 if is_on_floor() else profile.air_control*(1.0+wings)
	var ground_bonus := 1.0 + walk_bonus if is_on_floor() and not jump else 1.0
	velocity.x = move_toward(velocity.x, axis * profile.speed * speed_factor * ground_bonus,
		profile.acceleration * control * speed_factor * delta)
	velocity.y = minf(velocity.y + profile.gravity * delta, profile.fall_limit)
	if held and not down and profile.glide_limit > 0.0:
		velocity.y = minf(velocity.y, profile.glide_limit*(1.0-wings))
	if not held or down or rooted>0 or not dash.is_zero_approx() or not flight.is_zero_approx() or is_on_floor():
		if lifting:
			velocity.y = maxf(velocity.y,0)
		lift_top = INF
		lifting = false
	if is_on_floor() and rooted <= 0:
		if down:
			_drop_through()
		elif jump:
			velocity.x = clampf(velocity.x,-profile.speed*speed_factor,profile.speed*speed_factor)
			velocity.y = -profile.jump_speed
			for i in get_slide_collision_count():
				var contact := get_slide_collision(i)
				var floor_body := contact.get_collider()
				if contact.get_normal().y >= -0.9:
					continue
				var ratio := float(floor_body.get_meta("jump_ratio",1.0))
				if floor_body.has_meta("jump_height"):
					var height := float(floor_body.get_meta("jump_height"))
					velocity.y = -sqrt(2.0 * profile.gravity * height)
					if ratio<1.0 and held:
						lift_top = position.y-height
						lift_speed = floor_body.get_meta("lift_speed",550.0)
				# Compensa o primeiro passo da física, que ainda não aplica gravidade.
				var half_step := profile.gravity * delta * 0.5
				velocity.y = minf(0.0,(velocity.y-half_step)*sqrt(ratio)+half_step)
				break
	# Segurar até o ápice aciona o elevador da passagem, sem outro salto.
	if lift_top != INF and (velocity.y>=-30.0 or lifting):
		if position.y<=lift_top+0.1 or position.y-lift_top>600 or is_on_ceiling():
			lift_top = INF
			lifting = false
			velocity.y = maxf(velocity.y,0)
		else:
			lifting = true
			velocity.y = -minf(lift_speed,(position.y-lift_top)/delta)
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
