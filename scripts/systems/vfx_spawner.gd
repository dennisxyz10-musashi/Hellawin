class_name VfxSpawner
extends Node

const TEX_DIR := "res://assets/shared/vfx/textures/"
const FAMILY_TEXTURES := {
	&"Fire": "flame_01.png",
	&"Ice": "star_04.png",
	&"Lightning": "spark_02.png",
	&"Plasma": "flare_01.png",
	&"Slash": "trace_01.png",
	&"Impact": "spark_01.png",
	&"Explosion": "fire_02.png",
	&"Shockwave": "circle_03.png",
	&"Vortex": "twirl_01.png",
	&"Portal": "twirl_02.png",
	&"Shield": "circle_05.png",
	&"Aura": "magic_01.png",
	&"Smoke": "smoke_01.png",
	&"Nature": "spark_01.png",
	&"Spectral": "smoke_04.png",
	&"MagicCircle": "magic_03.png",
	&"ProjectileTrail": "trace_01.png",
	&"GroundEffect": "fire_01.png",
	&"StatusEffect": "star_01.png",
	&"Destruction": "circle_01.png",
}

static var quality_scale := 1.0 # 1.0 Alto, 0.65 Medio (Steam Deck), 0.30 Baixo

static func texture_for(family: StringName) -> Texture2D:
	var fname: String = FAMILY_TEXTURES.get(family, "spark_01.png")
	var path := TEX_DIR + fname
	return load(path) as Texture2D if ResourceLoader.exists(path) else null

static func effective_particles(base_amount: int, reduced_motion := false) -> int:
	var mult := 0.30 if reduced_motion else clampf(quality_scale, 0.25, 1.0)
	return maxi(2, roundi(base_amount * mult))

static func spawn(parent: Node, pos: Vector2, style: VfxStyle, reduced_motion := false) -> Node2D:
	if parent == null or style == null:
		return null
	var root_fx := Node2D.new()
	root_fx.global_position = pos
	root_fx.scale = style.scale
	root_fx.rotation = style.direction.angle() if not style.direction.is_zero_approx() else 0.0
	root_fx.z_index = -1 if style.family in [&"Aura", &"MagicCircle", &"GroundEffect"] else 12
	var tex := style.texture if style.texture else texture_for(style.family)

	if style.family in [&"MagicCircle", &"Shield", &"Aura", &"Portal"]:
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.modulate = Color(style.primary_color, style.opacity)
		spr.scale = Vector2.ONE * (0.28 * style.intensity)
		root_fx.add_child(spr)
	else:
		var particles := CPUParticles2D.new()
		particles.texture = tex
		particles.amount = effective_particles(style.particle_amount, reduced_motion)
		particles.lifetime = maxf(0.08, style.duration)
		particles.one_shot = not style.loop
		particles.explosiveness = 0.85 if not style.loop else 0.15
		particles.direction = Vector2.RIGHT
		particles.spread = 35.0 if style.family in [&"Slash", &"ProjectileTrail", &"Lightning"] else 180.0
		particles.initial_velocity_min = style.speed * 0.5
		particles.initial_velocity_max = style.speed
		particles.gravity = Vector2(0, -40.0) if style.family in [&"Fire", &"Smoke", &"Spectral"] else Vector2.ZERO
		particles.scale_amount_min = 0.08 * style.intensity
		particles.scale_amount_max = 0.22 * style.intensity
		particles.color = Color(style.primary_color, style.opacity)
		particles.emitting = true
		root_fx.add_child(particles)

	parent.add_child(root_fx)
	if not style.loop and DisplayServer.get_name() != "headless":
		var tw := root_fx.create_tween()
		tw.tween_property(root_fx, "modulate:a", 0.0, maxf(0.1, style.duration))
		tw.finished.connect(root_fx.queue_free)
	return root_fx
