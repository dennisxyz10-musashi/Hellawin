extends RefCounted

const K = HeroDefinition.Kit
const ART = {
	K.PHANTOM: preload("res://assets/art/phantom_vfx.png"),
	K.ANKH: preload("res://assets/art/ankh_vfx.png"),
	K.BANSHEE: preload("res://assets/art/banshee_vfx.png"),
	K.CERBERUS: preload("res://assets/art/cerberus_vfx.png"),
	K.JACK: preload("res://assets/art/jack_vfx.png"),
	K.TAURUS: preload("res://assets/art/taurus_vfx.png"),
	K.BOITATA: preload("res://assets/art/boitata_vfx.png"),
	K.MEDUSA: preload("res://assets/art/medusa_vfx.png"),
	K.YETI: preload("res://assets/art/yeti_vfx.png")
}

static func paint(canvas: Node2D,kit: int,direction: Vector2,progress: float, slot := 0) -> void:
	if progress<0 or progress>=1 or not ART.has(kit) or canvas.get_node("/root/Music").reduced_motion:
		return
	var sheet: Texture2D = ART[kit]
	var cell := sheet.get_size()/Vector2(4,2)
	var frame := clampi(floori(progress*8),0,7)
	var region := Rect2(Vector2(frame%4,floori(frame/4.0))*cell,cell)
	var width: float = [103.0,88.0,148.0][slot]
	var extent := Vector2(width,width*cell.y/cell.x)
	if slot>0 and canvas.get_node("/root/Music").detail>0:
		var ink = preload("res://scripts/battle_ink.gd")
		var color := Color(canvas.hero.color,1-progress)
		ink.FX.stamp(canvas,ink.SIGIL if slot==2 else ink.RING,Vector2.ZERO,width*(0.32+0.22*progress),color,progress*PI)
	canvas.draw_set_transform(direction*32,direction.angle())
	canvas.draw_texture_rect_region(sheet,Rect2(-extent*0.5,extent),region,Color(1,1,1,minf(1,(1-progress)*4)))
	canvas.draw_set_transform(Vector2.ZERO)
