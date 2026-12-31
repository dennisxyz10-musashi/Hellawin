class_name Minimap
extends Control

const MAP_W := 3344.0
const MAP_H := 1880.0
const PAD := 6.0

var world: Node2D

func _ready() -> void:
	custom_minimum_size = Vector2(216, 122)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
	if is_instance_valid(world):
		queue_redraw()

func map_to_mini(pos: Vector2) -> Vector2:
	var inner := size - Vector2(PAD * 2.0, PAD * 2.0)
	return Vector2(
		PAD + clampf(pos.x / MAP_W, 0.0, 1.0) * inner.x,
		PAD + clampf(pos.y / MAP_H, 0.0, 1.0) * inner.y
	)

func visible_markers() -> Array:
	var markers := []
	if not is_instance_valid(world):
		return markers
	var hero = world.get("hero")
	var viewer: Vector2 = hero.position if is_instance_valid(hero) else Vector2.ZERO
	for unit in world.units:
		if not is_instance_valid(unit) or unit.hp <= 0:
			continue
		if unit.team != 0 and not world.sees(viewer, unit.position):
			continue
		markers.append({
			"pos": map_to_mini(unit.position),
			"kind": unit.kind,
			"team": unit.team,
		})
	if is_instance_valid(hero) and hero.visible:
		markers.append({"pos": map_to_mini(hero.position), "kind": 99, "team": 0})
	return markers

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("100d22d8"))
	draw_rect(Rect2(Vector2.ZERO, size), Color("6a4d94"), false, 2.0)
	if not is_instance_valid(world):
		return
	for y in [720.0, 1180.0, 1620.0]:
		var a := map_to_mini(Vector2(120, y))
		var b := map_to_mini(Vector2(MAP_W - 120, y))
		draw_line(a, b, Color("3c2f59"), 2.0)
	for fog in world.FOG:
		var tl := map_to_mini(fog.position)
		var br := map_to_mini(fog.position + fog.size)
		draw_rect(Rect2(tl, br - tl), Color("8a55c444"))
	for m in visible_markers():
		var col := Color("ffdf73")
		var r := 2.5
		if m.kind == 99:
			col = Color("ffdf73")
			r = 4.2
		elif m.kind == world.Kind.CORE:
			col = Color("52ddff") if m.team == 0 else Color("ff526b")
			r = 5.0
		elif m.kind == world.Kind.TOWER:
			col = Color("52ddff") if m.team == 0 else Color("ff526b")
			r = 3.5
		elif m.kind == world.Kind.NEUTRAL:
			col = Color("c58bff")
			r = 3.0
		else:
			col = Color("52ddff") if m.team == 0 else Color("ff526b")
		draw_circle(m.pos, r, col)
