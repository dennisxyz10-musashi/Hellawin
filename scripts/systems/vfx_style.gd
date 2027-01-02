class_name VfxStyle
extends Resource

const FAMILIES := [
	&"Fire", &"Ice", &"Lightning", &"Plasma", &"Slash",
	&"Impact", &"Explosion", &"Shockwave", &"Vortex", &"Portal",
	&"Shield", &"Aura", &"Smoke", &"Nature", &"Spectral",
	&"MagicCircle", &"ProjectileTrail", &"GroundEffect", &"StatusEffect", &"Destruction",
]

@export var family: StringName = &"Impact"
@export var primary_color := Color("ffab55")
@export var secondary_color := Color("52ddff")
@export var scale := Vector2.ONE
@export_range(0.1, 3.0, 0.05) var intensity := 1.0
@export_range(0.05, 1.0, 0.05) var opacity := 0.9
@export var direction := Vector2.RIGHT
@export_range(0.05, 10.0, 0.05) var duration := 0.45
@export_range(10.0, 1200.0, 10.0) var speed := 180.0
@export_range(2, 80, 1) var particle_amount := 14
@export var loop := false
@export var texture: Texture2D
