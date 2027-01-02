extends Node2D

const WINDUP := 0.16
var skill: AbilityDefinition
var damage: int
var side: float
var traveled := 0.0
var age := 0.0
var struck: Array[RID] = []
var source: RID
var stopped := false
var tail := 0.25
var deal: Callable
var control: Callable

func launch(actor: CharacterBody2D, aim: Vector2, ability: AbilityDefinition, power: int, hit: Callable, duration: Callable) -> void:
	set_meta("caster",actor.global_position)
	deal = hit
	control = duration
	skill = ability
	damage = power
	source = actor.get_rid()
	struck.append(source)
	if actor.is_in_group("duelists"):
		for ally in get_tree().get_nodes_in_group("duelists"):
			if ally != actor and ally.collision_layer == actor.collision_layer:
				struck.append(ally.get_rid())
	side = -1.0 if aim.x < 0 else 1.0
	var shape := actor.get_node("CollisionShape2D") as CollisionShape2D
	global_position = shape.global_position + Vector2.DOWN * shape.shape.get_rect().size.y * 0.5
	z_index = 4

func _physics_process(delta: float) -> void:
	age += delta
	queue_redraw()
	if age < WINDUP:
		return
	if stopped:
		tail -= delta
		if tail <= 0:
			queue_free()
		return
	var space := get_world_2d().direct_space_state
	var terrain: Array[RID] = [source]
	for target in get_tree().get_nodes_in_group("training_targets"):
		terrain.append(target.get_rid())
	var start := traveled
	var limit := minf(skill.effective_reach(), traveled + skill.speed * delta)
	# Seguir o mesmo piso em passos curtos, inclusive com física lenta.
	while traveled < limit:
		var next := minf(traveled + 4.0, limit)
		var point := global_position + Vector2(side * next, -3)
		var wall := PhysicsRayQueryParameters2D.create(
			global_position + Vector2(side * traveled, -3), point, 1 | 8 | 32, terrain)
		var floor_ray := PhysicsRayQueryParameters2D.create(point, point + Vector2.DOWN * 7, 1, terrain)
		if not space.intersect_ray(wall).is_empty() or space.intersect_ray(floor_ray).is_empty():
			stopped = true
			break
		traveled = next
	if traveled > start:
		var query := PhysicsShapeQueryParameters2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(traveled - start, skill.wave_height)
		query.shape = box
		query.transform = Transform2D(0, global_position + Vector2(side * (start + traveled) / 2, -box.size.y / 2))
		query.exclude = struck
		for hit in space.intersect_shape(query):
			var target = hit.collider
			if target.is_in_group("training_targets") and not struck.has(hit.rid):
				if target.has_method("is_structure") and target.is_structure() and not skill.damages_structures:
					continue
				struck.append(hit.rid)
				if deal.is_valid() and deal.call(target,damage,true,skill) > 0:
					target.restrain(control.call(skill.duration,target), skill.snare_radius)
	stopped = stopped or traveled >= skill.effective_reach()

const Ink = preload("res://scripts/battle_ink.gd")

func _draw() -> void:
	var settings = get_node("/root/Music")
	var rich: bool = settings.detail>0 and not settings.reduced_motion
	var green := Color(0.35,1,0.58,clampf(tail/0.25,0,1))
	if rich and age>=WINDUP:
		Ink.FX.stamp(self,Ink.FX.flash,Vector2(side*traveled,-13),52,green)
		Ink.FX.stamp(self,Ink.SMOKE,Vector2(side*maxf(0,traveled-42),-18),58,green,age)
	draw_set_transform(Vector2.ZERO,0,Vector2(side,1))
	if age<WINDUP+0.18:
		var y := -94.0*(1.0-pow(minf(age/WINDUP,1),2)) if rich else 0.0
		var cuff := Rect2(8,y-66,42,32)
		var thumb := PackedVector2Array([Vector2(38,y-45),Vector2(58,y-41),Vector2(63,y-24),Vector2(49,y-23),Vector2(41,y-32)])
		draw_colored_polygon(thumb,Color("24635d"))
		draw_polyline(thumb,green,2,true)
		draw_rect(cuff,Color("203343"))
		draw_rect(cuff,green,false,3)
		for bolt in [14,44]:
			draw_circle(Vector2(bolt,y-57),3,Color("89abb7"))
		draw_circle(Vector2(29,y-54),9,Color("113141"))
		draw_circle(Vector2(29,y-54),6,green)
		draw_circle(Vector2(29,y-54),3,Color.WHITE)
		for i in 4:
			var h := 28+sin(i*PI/3)*5
			var knuckle := Rect2(2+14*i,y-h,13,h)
			draw_rect(knuckle,Color("174456"))
			draw_rect(knuckle,green,false,2)
			draw_line(knuckle.position+Vector2(3,5),knuckle.position+Vector2(9,5),Color.WHITE,2)
		draw_line(Vector2(7,y-41),Vector2(50,y-41),green,5)
	if age<WINDUP:
		return
	if rich and traveled>2:
		# Fragmentos presos ao avanço da frente, sem criar corpos físicos.
		for i in 7:
			var phase := fposmod(traveled/105.0+i*0.37,1.0)
			var dx := phase*(62+8*i)
			if dx>=traveled:
				continue
			var h := 4*phase*(1-phase)*skill.wave_height*(0.42+0.07*i)
			var p := Vector2(traveled-dx,-h-4)
			var edge := Vector2.from_angle(phase*6+i)*(3+i%3)
			var cross_edge := edge.orthogonal()*0.65
			var opacity := green.a*(1-phase)
			draw_colored_polygon(PackedVector2Array([p-edge,p+cross_edge,p+edge,p-cross_edge]),Color("223855",opacity))
			draw_line(p+cross_edge,p+edge,Color("caffd6",opacity),1.5,true)
	for i in 9:
		var x := traveled-i*18
		if x<1:
			break
		var h := skill.wave_height*(1.0-i*0.1)*(0.82+0.17*cos(i*4))
		var tip := Vector2(x,-h)
		var base := Vector2(maxf(0,x-24),0)
		var joint := Vector2(maxf(0,x-6),-h*0.39)
		draw_colored_polygon(PackedVector2Array([base,tip,Vector2(x,0)]),Color("193c4d",green.a))
		draw_colored_polygon(PackedVector2Array([base,tip,joint]),Color(green,green.a*0.7))
		draw_line(base,tip,green,2.5,true)
		if rich:
			draw_line(tip,tip+Vector2(-3,-6),Color(Color.WHITE,green.a),2,true)
	draw_line(Vector2(maxf(0,traveled-165),-3),Vector2(traveled,-3),green,4)
