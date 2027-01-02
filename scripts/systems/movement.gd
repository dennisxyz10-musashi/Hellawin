extends CharacterBody2D

@export var profile: MovementProfile
var ignored_floor: PhysicsBody2D
var drop_contacts: Array[PhysicsBody2D] = []
var speed_factor := 1.0
var wings := 0.0
var walk_bonus := 0.0
var flight := Vector2.ZERO
var dash := Vector2.ZERO
var rooted := 0.0
var lifting := false
var jump_pending := 0.0
var drop_pending := 0.0
var edge_time := 0.0
var edge_ratio := 1.0
var lift_top := INF
var lift_speed := 0.0

func step_movement(delta: float, axis: float, jump: bool, down: bool, held: bool) -> void:
	# Um toque durante a queda vale apenas para o próximo contato.
	drop_pending = maxf(0,drop_pending-delta)
	if jump or rooted>0 or not flight.is_zero_approx() or not dash.is_zero_approx() or (has_method("can_act") and not call("can_act")):
		drop_pending = 0.0
	elif down and velocity.y>0 and not is_on_floor():
		drop_pending = profile.drop_buffer
	if is_on_floor() and drop_pending>0:
		down = true
		drop_pending = 0.0
	# Só uma saída a pé permite a tolerância. O impulso do elevador exige contato.
	var can_use_edge := not down and rooted<=0 and flight.is_zero_approx() and dash.is_zero_approx()
	if not can_use_edge or lifting or lift_top!=INF or velocity.y<0 or (has_method("can_act") and not call("can_act")):
		edge_time = 0.0
	elif is_on_floor():
		edge_time = profile.edge_grace
		edge_ratio = 1.0
		for i in get_slide_collision_count():
			var floor_contact := get_slide_collision(i)
			if floor_contact.get_normal().y < -0.9:
				edge_ratio = float(floor_contact.get_collider().get_meta("jump_ratio",1.0))
				break
	else:
		edge_time = maxf(0,edge_time-delta)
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
	if axis*velocity.x<0 and is_on_floor():
		control *= profile.turn_boost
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
			edge_time = 0.0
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
	elif jump and edge_time>0 and can_use_edge:
		velocity.y = -profile.jump_speed*sqrt(edge_ratio)
		edge_time = 0.0
		jump_pending = 0.0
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
	if not drop_contacts.is_empty():
		var top: float = $CollisionShape2D.global_position.y - $CollisionShape2D.shape.size.y / 2.0
		for i in range(drop_contacts.size()-1,-1,-1):
			var surface := drop_contacts[i]
			if not is_instance_valid(surface) or top>surface.global_position.y or top<surface.global_position.y-$CollisionShape2D.shape.size.y-18:
				if is_instance_valid(surface):
					remove_collision_exception_with(surface)
				drop_contacts.remove_at(i)
		ignored_floor = null if drop_contacts.is_empty() else drop_contacts[0]

func reset_passage() -> void:
	for surface in drop_contacts:
		if is_instance_valid(surface):
			remove_collision_exception_with(surface)
	drop_contacts.clear()
	drop_pending = 0.0
	ignored_floor = null
	lifting = false
	lift_top = INF
	jump_pending = 0.0
	edge_time = 0.0

func constrain_motion(_delta: float) -> void:
	pass

func _drop_through() -> void:
	for index in get_slide_collision_count():
		var contact := get_slide_collision(index)
		var body := contact.get_collider() as PhysicsBody2D
		if body and body.is_in_group("one_way") and contact.get_normal().dot(up_direction) > 0.9:
			# Uma tecla deve liberar as duas peças de uma emenda.
			_ignore_surface(body)
			var half_width: float = $CollisionShape2D.shape.size.x*0.5
			for adjacent in get_tree().get_nodes_in_group("one_way"):
				if adjacent==body or not adjacent is PhysicsBody2D or adjacent.get_parent()!=body.get_parent():
					continue
				if absf(adjacent.global_position.y-body.global_position.y)>1 or adjacent.get_child_count()==0:
					continue
				var collider := adjacent.get_child(0) as CollisionShape2D
				if collider and collider.shape is RectangleShape2D and absf(collider.global_position.x-global_position.x)<=collider.shape.size.x*0.5+half_width+4:
					_ignore_surface(adjacent)
			return

func _ignore_surface(surface: PhysicsBody2D) -> void:
	if not drop_contacts.has(surface):
		if drop_contacts.is_empty():
			ignored_floor = surface
		drop_contacts.append(surface)
		add_collision_exception_with(surface)
