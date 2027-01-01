extends Resource

@export var seal: Texture2D = preload("res://assets/shared/vfx/textures/magic_01.png")
@export var vortex: Texture2D = preload("res://assets/shared/vfx/textures/twirl_02.png")
@export var flash: Texture2D = preload("res://assets/shared/vfx/textures/flare_01.png")
@export var spark: Texture2D = preload("res://assets/shared/vfx/textures/spark_02.png")
@export_range(0.0,1.0,0.05) var intensity := 0.75

func stamp(canvas: CanvasItem, texture: Texture2D, center: Vector2, radius: float, ink: Color, angle := 0.0) -> void:
	if not texture or intensity<=0:
		return
	canvas.draw_set_transform(center,angle)
	canvas.draw_texture_rect(texture,Rect2(-Vector2.ONE*radius,Vector2.ONE*radius*2),false,Color(ink,ink.a*intensity))
	canvas.draw_set_transform(Vector2.ZERO)
