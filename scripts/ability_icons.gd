extends RefCounted

const TEX_FLARE := preload("res://assets/shared/vfx/textures/flare_01.png")
const TEX_TWIRL := preload("res://assets/shared/vfx/textures/twirl_01.png")
const TEX_MAGIC := preload("res://assets/shared/vfx/textures/magic_01.png")
const TEX_RUNE := preload("res://assets/shared/vfx/textures/magic_03.png")
const TEX_SPARK := preload("res://assets/shared/vfx/textures/spark_01.png")
const TEX_STAR := preload("res://assets/shared/vfx/textures/star_04.png")
const TEX_CIRCLE := preload("res://assets/shared/vfx/textures/circle_03.png")
const TEX_FLAME := preload("res://assets/shared/vfx/textures/flame_01.png")

const ICO_SWORD := preload("res://assets/shared/icons/sword.svg")
const ICO_FLAME := preload("res://assets/shared/icons/flame.svg")
const ICO_SNOW := preload("res://assets/shared/icons/snowflake.svg")
const ICO_ZAP := preload("res://assets/shared/icons/zap.svg")
const ICO_SHIELD := preload("res://assets/shared/icons/shield.svg")

const SLOT_Q := 0
const SLOT_E := 1
const SLOT_ULT := 2
const SLOT_PASSIVE := 3
const SLOT_ATTACK := 4
const SLOT_RECALL := 5

const CERBERUS_COLORS := [Color("ff6e24"), Color("66e6ff"), Color("ffe64d")]

static func hex_points(center: Vector2, radius: float, flat_top := false) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var offset := 0.0 if flat_top else -PI * 0.5
	for i in 6:
		var a := offset + i * TAU / 6.0
		pts.append(center + Vector2(cos(a), sin(a)) * radius)
	return pts

static func palette(kit: int, slot: int, extra_head := 0) -> Array:
	if slot == SLOT_RECALL:
		return [Color("52ddff"), Color("9c6bff"), Color("11152c")]
	match kit:
		HeroDefinition.Kit.LYCAN:
			if slot == SLOT_ULT:
				return [Color("ff3b5c"), Color("ff9e3b"), Color("280c17")]
			return [Color("ff7f24"), Color("ffd075"), Color("26130d")]
		HeroDefinition.Kit.VESPER:
			if slot == SLOT_ULT:
				return [Color("ff2e63"), Color("c84bff"), Color("250a1e")]
			return [Color("ff487a"), Color("ffb3d1"), Color("260d1c")]
		HeroDefinition.Kit.FRANK:
			if slot == SLOT_E:
				return [Color("52ddff"), Color("9effbf"), Color("0f1f2b")]
			return [Color("58ee8a"), Color("52ddff"), Color("10241b")]
		HeroDefinition.Kit.SACI:
			if slot == SLOT_PASSIVE:
				return [Color("ff4d63"), Color("52ddff"), Color("23111c")]
			return [Color("3be0ff"), Color("ff5c74"), Color("0d202b")]
		HeroDefinition.Kit.PHANTOM:
			if slot == SLOT_ULT:
				return [Color("b36bff"), Color("52fff0"), Color("190e2e")]
			return [Color("66f5eb"), Color("a870ff"), Color("0e2129")]
		HeroDefinition.Kit.ANKH:
			if slot == SLOT_E:
				return [Color("ffdb6e"), Color("49f0de"), Color("241c0d")]
			return [Color("ffc947"), Color("4ce3d8"), Color("261b0e")]
		HeroDefinition.Kit.BANSHEE:
			if slot == SLOT_ULT:
				return [Color("e266ff"), Color("8ef0ff"), Color("200e2e")]
			return [Color("c68cff"), Color("ff80d5"), Color("1c102b")]
		HeroDefinition.Kit.CERBERUS:
			var c: Color = CERBERUS_COLORS[clampi(extra_head, 0, 2)]
			if slot == SLOT_E or slot == SLOT_ULT:
				return [Color("ff7326"), Color("66e6ff"), Color("261214")]
			return [c, Color("ffe894"), Color("221216")]
		HeroDefinition.Kit.JACK:
			if slot == SLOT_E:
				return [Color("72f5c8"), Color("ff9e2b"), Color("15211c")]
			return [Color("ff9b24"), Color("ff4726"), Color("29140c")]
		HeroDefinition.Kit.TAURUS:
			if slot == SLOT_ULT:
				return [Color("ff4040"), Color("ffb357"), Color("2b0d12")]
			return [Color("ff6f3d"), Color("ebb05c"), Color("26130e")]
		HeroDefinition.Kit.BOITATA:
			return [Color("ff7224"), Color("3cf2c4"), Color("24120c")]
		HeroDefinition.Kit.MEDUSA:
			if slot == SLOT_ULT:
				return [Color("ffe266"), Color("5eff82"), Color("142412")]
			return [Color("57ff7a"), Color("e8cf68"), Color("0f2415")]
		HeroDefinition.Kit.YETI:
			return [Color("66deff"), Color("e8fbff"), Color("0e1e2e")]
	return [Color("81ebff"), Color("ffbc65"), Color("18142b")]

static func draw_icon(ci: CanvasItem, center: Vector2, radius: float, kit: int, slot: int, alpha := 1.0, time := 0.0, extra_head := 0) -> void:
	var pal := palette(kit, slot, extra_head)
	var primary: Color = Color(pal[0], alpha)
	var accent: Color = Color(pal[1], alpha)
	var white := Color(1.0, 0.98, 1.0, alpha)
	var glow_sz := Vector2.ONE * (radius * 1.95)
	ci.draw_texture_rect(TEX_FLARE, Rect2(center - glow_sz * 0.5, glow_sz), false, Color(primary, 0.28 * alpha))

	if slot == SLOT_RECALL:
		_draw_recall(ci, center, radius, primary, accent, white, time, alpha)
		return

	match kit:
		HeroDefinition.Kit.LYCAN:
			_draw_lycan(ci, center, radius, slot, primary, accent, white, alpha)
		HeroDefinition.Kit.VESPER:
			_draw_vesper(ci, center, radius, slot, primary, accent, white, alpha)
		HeroDefinition.Kit.FRANK:
			_draw_frank(ci, center, radius, slot, primary, accent, white, alpha)
		HeroDefinition.Kit.SACI:
			_draw_saci(ci, center, radius, slot, primary, accent, white, alpha)
		HeroDefinition.Kit.PHANTOM:
			_draw_phantom(ci, center, radius, slot, primary, accent, white, alpha)
		HeroDefinition.Kit.ANKH:
			_draw_ankh(ci, center, radius, slot, primary, accent, white, alpha)
		HeroDefinition.Kit.BANSHEE:
			_draw_banshee(ci, center, radius, slot, primary, accent, white, alpha)
		HeroDefinition.Kit.CERBERUS:
			_draw_cerberus(ci, center, radius, slot, primary, accent, white, extra_head, alpha)
		HeroDefinition.Kit.JACK:
			_draw_jack(ci, center, radius, slot, primary, accent, white, alpha)
		HeroDefinition.Kit.TAURUS:
			_draw_taurus(ci, center, radius, slot, primary, accent, white, alpha)
		HeroDefinition.Kit.BOITATA:
			_draw_boitata(ci, center, radius, slot, primary, accent, white, alpha)
		HeroDefinition.Kit.MEDUSA:
			_draw_medusa(ci, center, radius, slot, primary, accent, white, alpha)
		HeroDefinition.Kit.YETI:
			_draw_yeti(ci, center, radius, slot, primary, accent, white, alpha)

static func _draw_recall(ci: CanvasItem, c: Vector2, r: float, p: Color, a: Color, w: Color, time: float, alpha: float) -> void:
	# Portal de teleporte de volta para a base (tecla F)
	var swirl := Vector2.ONE * (r * 1.95)
	ci.draw_texture_rect(TEX_TWIRL, Rect2(c - swirl * 0.5, swirl), false, Color(p, 0.55 * alpha))
	ci.draw_texture_rect(TEX_MAGIC, Rect2(c - Vector2.ONE * r * 0.8, Vector2.ONE * r * 1.6), false, Color(a, 0.42 * alpha))
	# Base portal ellipse
	var ring := PackedVector2Array()
	for i in 19:
		var ang := i * TAU / 18.0
		ring.append(c + Vector2(cos(ang) * r * 0.62, r * 0.44 + sin(ang) * r * 0.22))
	ci.draw_polyline(ring, p, 2.0, true)
	# Vertical warp beam
	ci.draw_colored_polygon(PackedVector2Array([
		c + Vector2(-r * 0.28, r * 0.42),
		c + Vector2(r * 0.28, r * 0.42),
		c + Vector2(r * 0.14, -r * 0.56),
		c + Vector2(-r * 0.14, -r * 0.56),
	]), Color(p, 0.34 * alpha))
	# Base sanctuary chevron + core crystal
	ci.draw_colored_polygon(PackedVector2Array([
		c + Vector2(0, -r * 0.62),
		c + Vector2(r * 0.36, -r * 0.14),
		c + Vector2(r * 0.17, -r * 0.14),
		c + Vector2(0, -r * 0.36),
		c + Vector2(-r * 0.17, -r * 0.14),
		c + Vector2(-r * 0.36, -r * 0.14),
	]), w)
	ci.draw_colored_polygon(PackedVector2Array([
		c + Vector2(0, -r * 0.16),
		c + Vector2(r * 0.2, r * 0.12),
		c + Vector2(0, r * 0.36),
		c + Vector2(-r * 0.2, r * 0.12),
	]), a)
	# Orbiting warp spark
	var orbit := c + Vector2(cos(time * 2.4) * r * 0.56, sin(time * 2.4) * r * 0.22)
	ci.draw_circle(orbit, maxf(1.8, r * 0.11), w)

static func _claw_slashes(ci: CanvasItem, c: Vector2, r: float, p: Color, w: Color, tilt := -0.35) -> void:
	for k in [-1, 0, 1]:
		var off := Vector2(k * r * 0.28, -k * r * 0.12)
		var dir := Vector2.from_angle(tilt)
		var perp := Vector2(-dir.y, dir.x)
		var a := c + off - dir * r * 0.56
		var b := c + off + dir * r * 0.58
		var mid := (a + b) * 0.5 + perp * r * 0.15
		ci.draw_colored_polygon(PackedVector2Array([
			a,
			mid + perp * r * 0.11,
			b,
			mid - perp * r * 0.04,
		]), p)
		ci.draw_polyline(PackedVector2Array([a, mid + perp * r * 0.04, b]), w, 1.4, true)

static func _draw_lycan(ci: CanvasItem, c: Vector2, r: float, slot: int, p: Color, a: Color, w: Color, alpha: float) -> void:
	match slot:
		SLOT_ATTACK:
			_claw_slashes(ci, c, r * 0.95, p, w, -0.55)
		SLOT_Q: # Savage Rush
			ci.draw_line(c + Vector2(-r * 0.65, -r * 0.2), c + Vector2(r * 0.1, -r * 0.2), a, 2.0)
			ci.draw_line(c + Vector2(-r * 0.7, r * 0.18), c + Vector2(r * 0.05, r * 0.18), p, 2.0)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(r * 0.66, 0),
				c + Vector2(-r * 0.08, -r * 0.48),
				c + Vector2(r * 0.12, 0),
				c + Vector2(-r * 0.08, r * 0.48),
			]), p)
			_claw_slashes(ci, c + Vector2(r * 0.1, 0), r * 0.55, a, w, -0.25)
		SLOT_E: # Primal Howl
			ci.draw_arc(c + Vector2(-r * 0.12, 0), r * 0.34, -0.9, 0.9, 14, a, 2.5, true)
			ci.draw_arc(c + Vector2(-r * 0.12, 0), r * 0.58, -0.95, 0.95, 16, p, 2.4, true)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.54, r * 0.24),
				c + Vector2(-r * 0.38, -r * 0.48),
				c + Vector2(-r * 0.12, -r * 0.16),
				c + Vector2(r * 0.14, -r * 0.4),
				c + Vector2(r * 0.02, r * 0.24),
			]), w)
		SLOT_ULT: # Blood Moon
			ci.draw_texture_rect(TEX_FLAME, Rect2(c - Vector2.ONE * r * 0.95, Vector2.ONE * r * 1.9), false, Color(p, 0.52 * alpha))
			ci.draw_circle(c, r * 0.5, p)
			ci.draw_circle(c + Vector2(r * 0.16, -r * 0.1), r * 0.36, Color(0.14, 0.03, 0.08, alpha))
			ci.draw_arc(c, r * 0.56, 0, TAU, 24, a, 2.0, true)
			_claw_slashes(ci, c, r * 0.52, w, w, -0.7)
		SLOT_PASSIVE: # Blood Scent
			ci.draw_arc(c, r * 0.58, 0, TAU, 20, Color(p, 0.45 * alpha), 1.5, true)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, -r * 0.55),
				c + Vector2(r * 0.34, r * 0.1),
				c + Vector2(0, r * 0.5),
				c + Vector2(-r * 0.34, r * 0.1),
			]), p)
			ci.draw_circle(c + Vector2(0, r * 0.12), r * 0.2, w)

static func _draw_vesper(ci: CanvasItem, c: Vector2, r: float, slot: int, p: Color, a: Color, w: Color, alpha: float) -> void:
	match slot:
		SLOT_ATTACK: # Blood Pistols
			for dir in [-1.0, 1.0]:
				ci.draw_colored_polygon(PackedVector2Array([
					c + Vector2(dir * r * 0.62, -r * 0.22 * dir),
					c + Vector2(-dir * r * 0.45, r * 0.34 * dir),
					c + Vector2(-dir * r * 0.3, r * 0.48 * dir),
				]), p)
			ci.draw_texture_rect(TEX_SPARK, Rect2(c - Vector2.ONE * r * 0.65, Vector2.ONE * r * 1.3), false, Color(w, 0.85 * alpha))
		SLOT_Q: # Crimson Lance
			ci.draw_line(c + Vector2(-r * 0.62, r * 0.48), c + Vector2(r * 0.58, -r * 0.44), a, 2.5, true)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(r * 0.66, -r * 0.5),
				c + Vector2(r * 0.02, -r * 0.32),
				c + Vector2(r * 0.18, -r * 0.12),
				c + Vector2(r * 0.3, r * 0.08),
			]), p)
			ci.draw_circle(c + Vector2(r * 0.42, -r * 0.32), r * 0.12, w)
		SLOT_E: # Blood Pact (Bat wings)
			ci.draw_arc(c, r * 0.56, 0, TAU, 24, Color(p, 0.5 * alpha), 1.6, true)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, -r * 0.24),
				c + Vector2(r * 0.22, -r * 0.46),
				c + Vector2(r * 0.66, -r * 0.08),
				c + Vector2(r * 0.38, r * 0.28),
				c + Vector2(r * 0.18, r * 0.08),
				c + Vector2(0, r * 0.42),
				c + Vector2(-r * 0.18, r * 0.08),
				c + Vector2(-r * 0.38, r * 0.28),
				c + Vector2(-r * 0.66, -r * 0.08),
				c + Vector2(-r * 0.22, -r * 0.46),
			]), p)
			ci.draw_circle(c + Vector2(-r * 0.1, -r * 0.06), r * 0.07, w)
			ci.draw_circle(c + Vector2(r * 0.1, -r * 0.06), r * 0.07, w)
		SLOT_ULT: # Scarlet Eclipse
			ci.draw_texture_rect(TEX_MAGIC, Rect2(c - Vector2.ONE * r * 0.9, Vector2.ONE * r * 1.8), false, Color(a, 0.65 * alpha))
			ci.draw_circle(c, r * 0.52, p)
			ci.draw_circle(c, r * 0.34, Color(0.11, 0.02, 0.1, alpha))
			ci.draw_arc(c, r * 0.42, 0, TAU, 24, w, 2.0, true)
		SLOT_PASSIVE: # Hemophagia
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, -r * 0.54),
				c + Vector2(r * 0.38, r * 0.08),
				c + Vector2(0, r * 0.52),
				c + Vector2(-r * 0.38, r * 0.08),
			]), p)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.24, -r * 0.12),
				c + Vector2(-r * 0.12, r * 0.22),
				c + Vector2(-r * 0.02, -r * 0.12),
			]), w)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(r * 0.02, -r * 0.12),
				c + Vector2(r * 0.12, r * 0.22),
				c + Vector2(r * 0.24, -r * 0.12),
			]), w)

static func _draw_frank(ci: CanvasItem, c: Vector2, r: float, slot: int, p: Color, a: Color, w: Color, alpha: float) -> void:
	match slot:
		SLOT_ATTACK: # Hydraulic Fists
			ci.draw_rect(Rect2(c - Vector2(r * 0.44, r * 0.36), Vector2(r * 0.88, r * 0.62)), p)
			ci.draw_rect(Rect2(c - Vector2(r * 0.44, r * 0.36), Vector2(r * 0.88, r * 0.62)), w, false, 1.8)
			for i in 3:
				var x := c.x - r * 0.24 + i * r * 0.24
				ci.draw_line(Vector2(x, c.y - r * 0.36), Vector2(x, c.y - r * 0.04), Color(0.08, 0.16, 0.12, alpha), 2.0)
			ci.draw_rect(Rect2(c - Vector2(r * 0.28, -r * 0.28), Vector2(r * 0.56, r * 0.22)), a)
		SLOT_Q: # Thunder Slam
			ci.draw_arc(c + Vector2(0, r * 0.22), r * 0.54, PI, TAU, 16, p, 2.5, true)
			ci.draw_texture_rect(ICO_ZAP, Rect2(c - Vector2.ONE * r * 0.54, Vector2.ONE * r * 1.08), false, w)
		SLOT_E: # Magnetic Grip
			ci.draw_arc(c, r * 0.46, -PI * 0.82, PI * 0.82, 18, p, 4.5, true)
			ci.draw_circle(c + Vector2(-r * 0.38, -r * 0.26), r * 0.12, w)
			ci.draw_circle(c + Vector2(-r * 0.38, r * 0.26), r * 0.12, w)
			ci.draw_polyline(PackedVector2Array([
				c + Vector2(-r * 0.32, -r * 0.22),
				c + Vector2(-r * 0.08, 0),
				c + Vector2(-r * 0.32, r * 0.22),
			]), a, 2.0, true)
		SLOT_ULT: # Ruptura Sismica
			ci.draw_texture_rect(TEX_SPARK, Rect2(c - Vector2.ONE * r * 0.85, Vector2.ONE * r * 1.7), false, Color(a, 0.7 * alpha))
			ci.draw_polyline(PackedVector2Array([
				c + Vector2(-r * 0.62, r * 0.38),
				c + Vector2(-r * 0.22, r * 0.08),
				c + Vector2(0, r * 0.44),
				c + Vector2(r * 0.26, r * 0.04),
				c + Vector2(r * 0.62, r * 0.38),
			]), p, 3.0, true)
			ci.draw_texture_rect(ICO_ZAP, Rect2(c - Vector2(r * 0.36, r * 0.62), Vector2.ONE * r * 0.72), false, w)
		SLOT_PASSIVE: # Living Battery
			ci.draw_rect(Rect2(c - Vector2(r * 0.32, r * 0.42), Vector2(r * 0.64, r * 0.88)), Color(p, 0.3 * alpha))
			ci.draw_rect(Rect2(c - Vector2(r * 0.32, r * 0.42), Vector2(r * 0.64, r * 0.88)), p, false, 2.0)
			ci.draw_rect(Rect2(c - Vector2(r * 0.16, r * 0.56), Vector2(r * 0.32, r * 0.14)), a)
			ci.draw_texture_rect(ICO_ZAP, Rect2(c - Vector2.ONE * r * 0.34, Vector2.ONE * r * 0.68), false, w)

static func _draw_saci(ci: CanvasItem, c: Vector2, r: float, slot: int, p: Color, a: Color, w: Color, alpha: float) -> void:
	match slot:
		SLOT_ATTACK: # Wind Shot
			ci.draw_arc(c + Vector2(-r * 0.15, 0), r * 0.52, -1.1, 1.1, 16, p, 3.6, true)
			ci.draw_arc(c + Vector2(-r * 0.25, 0), r * 0.36, -0.9, 0.9, 14, w, 1.8, true)
		SLOT_Q: # Twister
			ci.draw_texture_rect(TEX_TWIRL, Rect2(c - Vector2.ONE * r * 0.85, Vector2.ONE * r * 1.7), false, Color(p, 0.62 * alpha))
			for i in 4:
				var y := c.y - r * 0.42 + i * r * 0.28
				var span := r * (0.56 - i * 0.12)
				ci.draw_line(Vector2(c.x - span, y), Vector2(c.x + span, y), w if i == 0 else p, 2.4, true)
		SLOT_E: # Wind Rider (cap + slipstream)
			for i in 3:
				var y := c.y - r * 0.26 + i * r * 0.26
				ci.draw_line(Vector2(c.x - r * 0.6, y), Vector2(c.x + r * 0.48, y), p, 2.2, true)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.38, r * 0.14),
				c + Vector2(-r * 0.08, -r * 0.52),
				c + Vector2(r * 0.48, -r * 0.22),
				c + Vector2(r * 0.26, r * 0.16),
			]), a)
		SLOT_ULT: # Hurricane
			ci.draw_texture_rect(TEX_TWIRL, Rect2(c - Vector2.ONE * r * 1.0, Vector2.ONE * r * 2.0), false, Color(p, 0.82 * alpha))
			ci.draw_arc(c, r * 0.56, 0, PI * 1.4, 20, w, 2.4, true)
			ci.draw_arc(c, r * 0.34, PI, TAU * 1.2, 18, a, 2.2, true)
		SLOT_PASSIVE: # Mischief (Red Cap)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.44, r * 0.36),
				c + Vector2(-r * 0.18, -r * 0.52),
				c + Vector2(r * 0.46, -r * 0.24),
				c + Vector2(r * 0.34, r * 0.36),
			]), p)
			ci.draw_texture_rect(TEX_STAR, Rect2(c + Vector2(r * 0.08, -r * 0.48), Vector2.ONE * r * 0.55), false, w)

static func _draw_phantom(ci: CanvasItem, c: Vector2, r: float, slot: int, p: Color, a: Color, w: Color, alpha: float) -> void:
	match slot:
		SLOT_ATTACK: # Ectoplasmic Pulse
			ci.draw_circle(c, r * 0.34, p)
			ci.draw_arc(c, r * 0.54, 0, TAU, 20, a, 2.0, true)
			ci.draw_line(c + Vector2(-r * 0.58, -r * 0.14), c + Vector2(r * 0.58, -r * 0.14), w, 1.5)
		SLOT_Q: # Soul Rift
			ci.draw_texture_rect(TEX_RUNE, Rect2(c - Vector2.ONE * r * 0.82, Vector2.ONE * r * 1.64), false, Color(a, 0.65 * alpha))
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, -r * 0.62),
				c + Vector2(r * 0.24, 0),
				c + Vector2(0, r * 0.62),
				c + Vector2(-r * 0.24, 0),
			]), p)
			ci.draw_line(c + Vector2(0, -r * 0.48), c + Vector2(0, r * 0.48), w, 2.0)
		SLOT_E: # Possession
			ci.draw_arc(c, r * 0.46, PI, TAU, 16, p, 2.6, true)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.42, 0),
				c + Vector2(r * 0.42, 0),
				c + Vector2(r * 0.34, r * 0.5),
				c + Vector2(0, r * 0.3),
				c + Vector2(-r * 0.34, r * 0.5),
			]), Color(a, 0.8 * alpha))
			ci.draw_circle(c + Vector2(-r * 0.16, -r * 0.06), r * 0.1, w)
			ci.draw_circle(c + Vector2(r * 0.16, -r * 0.06), r * 0.1, w)
		SLOT_ULT: # System Crash
			for dy in [-0.32, 0.0, 0.32]:
				ci.draw_line(c + Vector2(-r * 0.58, r * dy), c + Vector2(r * 0.58, r * dy), a, 2.0)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.42, -r * 0.42),
				c + Vector2(r * 0.42, r * 0.42),
				c + Vector2(r * 0.24, r * 0.42),
				c + Vector2(-r * 0.42, -r * 0.24),
			]), p)
			ci.draw_line(c + Vector2(r * 0.45, -r * 0.45), c + Vector2(-r * 0.45, r * 0.45), w, 3.0, true)
		SLOT_PASSIVE: # Residual Haunting
			ci.draw_circle(c + Vector2(-r * 0.14, 0), r * 0.34, Color(a, 0.45 * alpha))
			ci.draw_circle(c + Vector2(r * 0.14, 0), r * 0.32, p)
			ci.draw_circle(c + Vector2(r * 0.14, 0), r * 0.14, w)

static func _draw_ankh(ci: CanvasItem, c: Vector2, r: float, slot: int, p: Color, a: Color, w: Color, alpha: float) -> void:
	match slot:
		SLOT_ATTACK: # Cursed Staff
			ci.draw_line(c + Vector2(-r * 0.42, r * 0.56), c + Vector2(r * 0.28, -r * 0.32), p, 3.0, true)
			ci.draw_arc(c + Vector2(r * 0.28, -r * 0.34), r * 0.22, 0, TAU, 16, a, 2.2, true)
			ci.draw_circle(c + Vector2(r * 0.28, -r * 0.34), r * 0.09, w)
		SLOT_Q: # Binding Wraps
			for k in [-1, 0, 1]:
				ci.draw_line(c + Vector2(-r * 0.52, k * r * 0.24 - r * 0.12), c + Vector2(r * 0.52, k * r * 0.24 + r * 0.12), p, 3.2, true)
			ci.draw_line(c + Vector2(-r * 0.42, r * 0.36), c + Vector2(r * 0.42, -r * 0.36), a, 2.2, true)
		SLOT_E: # Pharaoh's Blessing (Ankh cross)
			ci.draw_texture_rect(TEX_MAGIC, Rect2(c - Vector2.ONE * r * 0.85, Vector2.ONE * r * 1.7), false, Color(a, 0.55 * alpha))
			ci.draw_arc(c + Vector2(0, -r * 0.28), r * 0.22, 0, TAU, 18, p, 3.0, true)
			ci.draw_line(c + Vector2(0, -r * 0.06), c + Vector2(0, r * 0.58), p, 3.2, true)
			ci.draw_line(c + Vector2(-r * 0.38, r * 0.12), c + Vector2(r * 0.38, r * 0.12), w, 3.0, true)
		SLOT_ULT: # Eternal Prison (Pyramid cage)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, -r * 0.6),
				c + Vector2(r * 0.58, r * 0.46),
				c + Vector2(-r * 0.58, r * 0.46),
			]), Color(p, 0.38 * alpha))
			ci.draw_polyline(PackedVector2Array([
				c + Vector2(0, -r * 0.6),
				c + Vector2(r * 0.58, r * 0.46),
				c + Vector2(-r * 0.58, r * 0.46),
				c + Vector2(0, -r * 0.6),
			]), p, 2.4, true)
			ci.draw_line(c + Vector2(-r * 0.28, 0), c + Vector2(r * 0.28, 0), a, 2.0)
			ci.draw_circle(c + Vector2(0, r * 0.14), r * 0.14, w)
		SLOT_PASSIVE: # Eternal Curse (Eye of Horus)
			ci.draw_arc(c, r * 0.46, -2.5, -0.64, 14, p, 2.4, true)
			ci.draw_arc(c, r * 0.46, 0.64, 2.5, 14, p, 2.4, true)
			ci.draw_circle(c, r * 0.18, a)
			ci.draw_circle(c, r * 0.08, w)

static func _draw_banshee(ci: CanvasItem, c: Vector2, r: float, slot: int, p: Color, a: Color, w: Color, alpha: float) -> void:
	match slot:
		SLOT_ATTACK: # Echo
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, -r * 0.46),
				c + Vector2(r * 0.46, 0),
				c + Vector2(0, r * 0.46),
				c + Vector2(-r * 0.46, 0),
			]), p)
			ci.draw_arc(c, r * 0.56, -0.8, 0.8, 12, w, 2.0, true)
		SLOT_Q: # Death Scream
			for i in 3:
				ci.draw_arc(c + Vector2(-r * 0.34, 0), r * (0.32 + i * 0.24), -0.85, 0.85, 16, w if i == 2 else p, 2.6, true)
			ci.draw_circle(c + Vector2(-r * 0.36, 0), r * 0.14, a)
		SLOT_E: # Sonic Pulse
			ci.draw_texture_rect(TEX_CIRCLE, Rect2(c - Vector2.ONE * r * 0.88, Vector2.ONE * r * 1.76), false, Color(p, 0.68 * alpha))
			ci.draw_arc(c, r * 0.52, 0, TAU, 24, a, 2.2, true)
			ci.draw_arc(c, r * 0.26, 0, TAU, 18, w, 2.0, true)
		SLOT_ULT: # Requiem
			ci.draw_texture_rect(TEX_SPARK, Rect2(c - Vector2.ONE * r * 0.9, Vector2.ONE * r * 1.8), false, Color(a, 0.72 * alpha))
			for i in 3:
				var rad := r * (0.24 + i * 0.18)
				ci.draw_arc(c, rad, i * 0.7, i * 0.7 + PI * 1.35, 18, w if i == 0 else p, 2.4, true)
		SLOT_PASSIVE: # Resonance (3 harmonic bars)
			for i in 3:
				var h: float = r * [0.46, 0.84, 0.58][i]
				var x := c.x + (i - 1) * r * 0.3
				ci.draw_line(Vector2(x, c.y - h * 0.5), Vector2(x, c.y + h * 0.5), w if i == 1 else p, 4.0, true)

static func _draw_cerberus(ci: CanvasItem, c: Vector2, r: float, slot: int, p: Color, a: Color, w: Color, head: int, alpha: float) -> void:
	match slot:
		SLOT_ATTACK: # Elemental Fang
			for s in [-1.0, 1.0]:
				ci.draw_colored_polygon(PackedVector2Array([
					c + Vector2(s * r * 0.42, -r * 0.42),
					c + Vector2(s * r * 0.14, -r * 0.42),
					c + Vector2(s * r * 0.24, r * 0.44),
				]), p)
			ci.draw_line(c + Vector2(-r * 0.44, -r * 0.42), c + Vector2(r * 0.44, -r * 0.42), w, 2.4)
		SLOT_Q: # Elemental Breath
			var ico: Texture2D = [ICO_FLAME, ICO_SNOW, ICO_ZAP][clampi(head, 0, 2)]
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.58, 0),
				c + Vector2(r * 0.54, -r * 0.46),
				c + Vector2(r * 0.54, r * 0.46),
			]), Color(p, 0.38 * alpha))
			ci.draw_texture_rect(ico, Rect2(c - Vector2.ONE * r * 0.46, Vector2.ONE * r * 0.92), false, w)
		SLOT_E: # Triple Shift
			ci.draw_arc(c, r * 0.44, 0, TAU, 24, Color(w, 0.45 * alpha), 1.8, true)
			for i in 3:
				var ang := -PI * 0.5 + i * TAU / 3.0
				var pt := c + Vector2(cos(ang), sin(ang)) * r * 0.44
				ci.draw_circle(pt, r * (0.2 if i == head else 0.14), Color(CERBERUS_COLORS[i], alpha))
				if i == head:
					ci.draw_arc(pt, r * 0.24, 0, TAU, 16, w, 1.8, true)
		SLOT_ULT: # Unleash Hell
			ci.draw_texture_rect(TEX_FLAME, Rect2(c - Vector2.ONE * r * 0.95, Vector2.ONE * r * 1.9), false, Color(p, 0.65 * alpha))
			for i in 3:
				var dx := (i - 1) * r * 0.34
				var col := Color(CERBERUS_COLORS[i], alpha)
				ci.draw_colored_polygon(PackedVector2Array([
					c + Vector2(dx, -r * 0.48),
					c + Vector2(dx + r * 0.16, r * 0.28),
					c + Vector2(dx - r * 0.16, r * 0.28),
				]), col)
			ci.draw_circle(c + Vector2(0, r * 0.1), r * 0.18, w)
		SLOT_PASSIVE: # Three Souls
			for i in 3:
				var dx := (i - 1) * r * 0.34
				var col := Color(CERBERUS_COLORS[i], alpha)
				ci.draw_circle(c + Vector2(dx, 0), r * (0.2 if i == head else 0.13), col)
				if i == head:
					ci.draw_arc(c + Vector2(dx, 0), r * 0.25, 0, TAU, 16, w, 1.8, true)

static func _draw_jack(ci: CanvasItem, c: Vector2, r: float, slot: int, p: Color, a: Color, w: Color, alpha: float) -> void:
	match slot:
		SLOT_ATTACK: # Flame Slash (Melee fire sword!)
			ci.draw_arc(c, r * 0.56, -2.4, 0.4, 18, a, 3.6, true)
			ci.draw_texture_rect(ICO_SWORD, Rect2(c - Vector2.ONE * r * 0.5, Vector2.ONE * r * 1.0), false, w)
		SLOT_Q: # Jack-O-Barrage (Pumpkin bomb)
			ci.draw_circle(c + Vector2(0, r * 0.08), r * 0.44, p)
			ci.draw_line(c + Vector2(0, -r * 0.36), c + Vector2(r * 0.12, -r * 0.58), Color("6fe67a", alpha), 2.8)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.24, -r * 0.02), c + Vector2(-r * 0.06, -r * 0.02), c + Vector2(-r * 0.15, -r * 0.18)]), w)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.06, -r * 0.02), c + Vector2(r * 0.24, -r * 0.02), c + Vector2(r * 0.15, -r * 0.18)]), w)
			ci.draw_arc(c + Vector2(0, r * 0.12), r * 0.22, 0.2, PI - 0.2, 12, Color(0.18, 0.05, 0.02, alpha), 2.6, true)
		SLOT_E: # Ghost Ride
			ci.draw_texture_rect(TEX_FLAME, Rect2(c - Vector2.ONE * r * 0.82, Vector2.ONE * r * 1.64), false, Color(a, 0.65 * alpha))
			ci.draw_arc(c + Vector2(r * 0.1, 0), r * 0.38, 0, TAU, 20, p, 3.0, true)
			ci.draw_line(c + Vector2(-r * 0.64, -r * 0.16), c + Vector2(-r * 0.12, -r * 0.16), w, 2.2)
			ci.draw_line(c + Vector2(-r * 0.58, r * 0.18), c + Vector2(-r * 0.14, r * 0.18), p, 2.2)
		SLOT_ULT: # Halloween Havoc
			ci.draw_texture_rect(TEX_FLAME, Rect2(c - Vector2.ONE * r * 1.0, Vector2.ONE * r * 2.0), false, Color(a, 0.78 * alpha))
			ci.draw_circle(c, r * 0.44, p)
			ci.draw_arc(c, r * 0.58, 0, TAU, 22, w, 1.8, true)
			ci.draw_texture_rect(ICO_FLAME, Rect2(c - Vector2.ONE * r * 0.36, Vector2.ONE * r * 0.72), false, w)
		SLOT_PASSIVE: # Trick or Treat
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.46, 0),
				c + Vector2(0, -r * 0.46),
				c + Vector2(r * 0.46, 0),
				c + Vector2(0, r * 0.46),
			]), p)
			ci.draw_circle(c, r * 0.18, w)

static func _draw_taurus(ci: CanvasItem, c: Vector2, r: float, slot: int, p: Color, a: Color, w: Color, alpha: float) -> void:
	match slot:
		SLOT_ATTACK: # Labyrinth Axe
			ci.draw_line(c + Vector2(-r * 0.44, r * 0.52), c + Vector2(r * 0.38, -r * 0.44), a, 3.0, true)
			ci.draw_arc(c + Vector2(r * 0.12, -r * 0.16), r * 0.42, -1.6, 0.6, 14, p, 4.2, true)
			ci.draw_arc(c + Vector2(r * 0.12, -r * 0.16), r * 0.42, 1.8, 3.8, 14, p, 4.2, true)
			ci.draw_circle(c + Vector2(r * 0.12, -r * 0.16), r * 0.11, w)
		SLOT_Q: # Horn Charge
			ci.draw_arc(c + Vector2(0, -r * 0.14), r * 0.5, 0.25, PI - 0.25, 18, w, 3.8, true)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, r * 0.52),
				c + Vector2(r * 0.34, r * 0.04),
				c + Vector2(-r * 0.34, r * 0.04),
			]), p)
		SLOT_E: # Gravity Cleave
			ci.draw_arc(c, r * 0.54, -2.6, 1.4, 20, p, 3.6, true)
			ci.draw_arc(c, r * 0.34, 0.4, 4.2, 16, a, 2.5, true)
			ci.draw_circle(c, r * 0.14, w)
		SLOT_ULT: # Unstoppable Fury (Holographic Labyrinth)
			ci.draw_rect(Rect2(c - Vector2.ONE * r * 0.5, Vector2.ONE * r * 1.0), p, false, 2.4)
			ci.draw_rect(Rect2(c - Vector2.ONE * r * 0.28, Vector2.ONE * r * 0.56), a, false, 2.2)
			ci.draw_line(c + Vector2(-r * 0.5, 0), c + Vector2(-r * 0.28, 0), w, 2.2)
			ci.draw_line(c + Vector2(r * 0.28, 0), c + Vector2(r * 0.5, 0), w, 2.2)
			ci.draw_circle(c, r * 0.12, w)
		SLOT_PASSIVE: # Momentum
			for i in [-1, 1]:
				var dx: float = i * r * 0.18
				ci.draw_polyline(PackedVector2Array([
					c + Vector2(dx - r * 0.22, -r * 0.36),
					c + Vector2(dx + r * 0.18, 0),
					c + Vector2(dx - r * 0.22, r * 0.36),
				]), w if i > 0 else p, 3.0, true)

static func _draw_boitata(ci: CanvasItem, c: Vector2, r: float, slot: int, p: Color, a: Color, w: Color, alpha: float) -> void:
	match slot:
		SLOT_ATTACK: # Ember Breath
			ci.draw_texture_rect(TEX_FLAME, Rect2(c - Vector2.ONE * r * 0.85, Vector2.ONE * r * 1.7), false, Color(p, 0.72 * alpha))
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.54, 0),
				c + Vector2(r * 0.52, -r * 0.36),
				c + Vector2(r * 0.3, 0),
				c + Vector2(r * 0.52, r * 0.36),
			]), a)
		SLOT_Q: # Wildfire
			ci.draw_texture_rect(ICO_FLAME, Rect2(c - Vector2.ONE * r * 0.54, Vector2.ONE * r * 1.08), false, p)
			ci.draw_texture_rect(ICO_FLAME, Rect2(c - Vector2.ONE * r * 0.32, Vector2.ONE * r * 0.64), false, a)
		SLOT_E: # Blazing Coil
			ci.draw_arc(c, r * 0.48, 0.3, TAU - 0.3, 22, p, 3.8, true)
			ci.draw_arc(c, r * 0.28, -0.5, PI * 1.4, 16, a, 2.4, true)
			ci.draw_circle(c + Vector2(r * 0.42, -r * 0.18), r * 0.12, w)
		SLOT_ULT: # Eternal Inferno
			ci.draw_texture_rect(TEX_FLAME, Rect2(c - Vector2.ONE * r * 1.02, Vector2.ONE * r * 2.04), false, Color(p, 0.85 * alpha))
			ci.draw_arc(c, r * 0.54, 0, TAU, 24, a, 2.6, true)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, -r * 0.44),
				c + Vector2(r * 0.3, r * 0.24),
				c + Vector2(0, r * 0.08),
				c + Vector2(-r * 0.3, r * 0.24),
			]), w)
		SLOT_PASSIVE: # Eternal Embers (Mystical Eye-Node)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.52, 0),
				c + Vector2(0, -r * 0.34),
				c + Vector2(r * 0.52, 0),
				c + Vector2(0, r * 0.34),
			]), p)
			ci.draw_circle(c, r * 0.16, a)
			ci.draw_line(c + Vector2(0, -r * 0.14), c + Vector2(0, r * 0.14), Color(0.1, 0.06, 0.04, alpha), 2.0)

static func _draw_medusa(ci: CanvasItem, c: Vector2, r: float, slot: int, p: Color, a: Color, w: Color, alpha: float) -> void:
	match slot:
		SLOT_ATTACK: # Venom Arrow
			ci.draw_arc(c + Vector2(-r * 0.16, 0), r * 0.52, -1.15, 1.15, 16, a, 2.6, true)
			ci.draw_line(c + Vector2(-r * 0.5, 0), c + Vector2(r * 0.56, 0), p, 2.6, true)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(r * 0.64, 0),
				c + Vector2(r * 0.3, -r * 0.2),
				c + Vector2(r * 0.3, r * 0.2),
			]), w)
		SLOT_Q: # Serpent Swarm
			for k in [-1, 0, 1]:
				var y: float = c.y + k * r * 0.3
				ci.draw_polyline(PackedVector2Array([
					Vector2(c.x - r * 0.54, y + r * 0.08),
					Vector2(c.x - r * 0.12, y - r * 0.08),
					Vector2(c.x + r * 0.28, y + r * 0.06),
				]), p, 2.6, true)
				ci.draw_circle(Vector2(c.x + r * 0.42, y), r * 0.1, w if k == 0 else a)
		SLOT_E: # Corrosive Shot
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, -r * 0.54),
				c + Vector2(r * 0.36, r * 0.12),
				c + Vector2(0, r * 0.48),
				c + Vector2(-r * 0.36, r * 0.12),
			]), p)
			ci.draw_circle(c + Vector2(-r * 0.38, r * 0.34), r * 0.1, a)
			ci.draw_circle(c + Vector2(r * 0.36, r * 0.3), r * 0.12, w)
		SLOT_ULT: # Petrifying Gaze
			ci.draw_texture_rect(TEX_MAGIC, Rect2(c - Vector2.ONE * r * 0.92, Vector2.ONE * r * 1.84), false, Color(a, 0.72 * alpha))
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.58, 0),
				c + Vector2(0, -r * 0.36),
				c + Vector2(r * 0.58, 0),
				c + Vector2(0, r * 0.36),
			]), p)
			ci.draw_circle(c, r * 0.18, Color(0.12, 0.16, 0.08, alpha))
			ci.draw_line(c + Vector2(0, -r * 0.16), c + Vector2(0, r * 0.16), w, 2.6)
		SLOT_PASSIVE: # Toxic Beauty
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, -r * 0.48),
				c + Vector2(r * 0.36, 0),
				c + Vector2(0, r * 0.48),
				c + Vector2(-r * 0.36, 0),
			]), p)
			ci.draw_arc(c, r * 0.52, 0, TAU, 18, a, 1.6, true)

static func _draw_yeti(ci: CanvasItem, c: Vector2, r: float, slot: int, p: Color, a: Color, w: Color, alpha: float) -> void:
	match slot:
		SLOT_ATTACK: # Punhos Frios
			ci.draw_rect(Rect2(c - Vector2(r * 0.38, r * 0.34), Vector2(r * 0.76, r * 0.68)), p)
			ci.draw_rect(Rect2(c - Vector2(r * 0.38, r * 0.34), Vector2(r * 0.76, r * 0.68)), w, false, 1.8)
			ci.draw_texture_rect(ICO_SNOW, Rect2(c - Vector2.ONE * r * 0.28, Vector2.ONE * r * 0.56), false, w)
		SLOT_Q: # Bola de Neve
			ci.draw_line(c + Vector2(-r * 0.62, -r * 0.14), c + Vector2(-r * 0.1, -r * 0.14), p, 2.2)
			ci.draw_line(c + Vector2(-r * 0.54, r * 0.16), c + Vector2(-r * 0.1, r * 0.16), p, 2.2)
			ci.draw_circle(c + Vector2(r * 0.14, 0), r * 0.42, w)
			ci.draw_arc(c + Vector2(r * 0.14, 0), r * 0.42, 0, TAU, 20, p, 2.2, true)
		SLOT_E: # Parede de Gelo
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.54, r * 0.46),
				c + Vector2(-r * 0.34, -r * 0.28),
				c + Vector2(-r * 0.1, r * 0.12),
				c + Vector2(r * 0.04, -r * 0.58),
				c + Vector2(r * 0.26, r * 0.06),
				c + Vector2(r * 0.46, -r * 0.22),
				c + Vector2(r * 0.56, r * 0.46),
			]), p)
			ci.draw_line(c + Vector2(r * 0.04, -r * 0.54), c + Vector2(r * 0.04, r * 0.42), w, 2.0)
		SLOT_ULT: # Tempestade Glacial
			ci.draw_texture_rect(TEX_TWIRL, Rect2(c - Vector2.ONE * r * 0.96, Vector2.ONE * r * 1.92), false, Color(p, 0.72 * alpha))
			ci.draw_texture_rect(ICO_SNOW, Rect2(c - Vector2.ONE * r * 0.52, Vector2.ONE * r * 1.04), false, w)
		SLOT_PASSIVE: # Permafrost
			ci.draw_texture_rect(ICO_SHIELD, Rect2(c - Vector2.ONE * r * 0.5, Vector2.ONE * r * 1.0), false, p)
			ci.draw_texture_rect(ICO_SNOW, Rect2(c - Vector2.ONE * r * 0.28, Vector2.ONE * r * 0.56), false, w)
