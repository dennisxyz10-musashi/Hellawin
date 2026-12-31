extends AnimatableBody2D

@export var travel: Vector2
@export_range(0.5, 30, 0.1, "suffix:s") var period := 4.0
@onready var start := position
var elapsed := 0.0

func _physics_process(delta: float) -> void:
	elapsed = fmod(elapsed + delta, period)
	position = start + travel * (0.5 - 0.5 * cos(TAU * elapsed / period))

func _ready() -> void:
	var trim := Node2D.new()
	add_child(trim)
	trim.draw.connect(_paint.bind(trim))

func _paint(trim: Node2D) -> void:
	var half: Vector2 = get_child(0).shape.size * 0.5
	var c := Color("88f7ff")
	trim.draw_rect(Rect2(-half,half*2),Color("211837"))
	trim.draw_line(-half,Vector2(half.x,-half.y),c,3)
	for side in [-1,1]:
		var x: float = side*(half.x-14)
		trim.draw_colored_polygon(PackedVector2Array([Vector2(x-10,half.y),Vector2(x+10,half.y),Vector2(x,half.y+16)]),Color("62dbff55"))
		trim.draw_line(Vector2(x-9,half.y),Vector2(x+9,half.y),c,3)
		for i in 3:
			var p := Vector2(side*(20+i*11),0)
			trim.draw_line(p-Vector2(2,3),p+Vector2(2,3),Color("976aaf"),3)
	trim.draw_polyline(PackedVector2Array([Vector2(-5,-2),Vector2(0,3),Vector2(5,-2)]),c,2)
