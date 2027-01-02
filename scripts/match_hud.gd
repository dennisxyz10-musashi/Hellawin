extends Control

const UI = preload("res://scripts/interface_style.gd")
const Icons = preload("res://scripts/ability_icons.gd")
const FONT_BODY := preload("res://assets/shared/ui/fonts/Exo2.ttf")
const FONT_DISPLAY := preload("res://assets/shared/ui/fonts/Oxanium.ttf")
const ICO_LOCK := preload("res://assets/shared/icons/lock.svg")
const ICO_COINS := preload("res://assets/shared/icons/coins.svg")
const ICO_TROPHY := preload("res://assets/shared/icons/trophy.svg")
const ICO_SHIELD := preload("res://assets/shared/icons/shield.svg")
const ICO_FLAME := preload("res://assets/shared/icons/flame.svg")
const TEX_FLARE := preload("res://assets/shared/vfx/textures/flare_01.png")

const TEAMS := [Color("59dcff"), Color("ff788f")]
const TALENT_MILESTONES := [3, 6, 9, 12, 15]
const TALENT_DESC := [
	"Recupera vida ao causar dano",
	"Reduz todo dano recebido",
	"Reduz recarga das habilidades",
]
const TALENT_COLORS := [Color("ff5c7a"), Color("59dcff"), Color("c894ff")]

@onready var w = get_parent().get_parent()
@onready var s = w.get_node("Hero/Combat/Skills")
@onready var progress = w.get_node("Progression")
@onready var audio = get_node("/root/Sfx")
@onready var music = get_node("/root/Music")

var gained := 0
var gold_time := 0.0
var attack_duration := 0.0
var respawn_duration := 0.0
var cooldown_totals := [0.0, 0.0, 0.0]
var ready_glow := [0.0, 0.0, 0.0]
var hp_tail := 1.0
var time := 0.0
var level := 0
var gold := -1
var towers := [4, 4]
var moon := false
var banner := ""
var life := 0.0
var banner_color := UI.GOLD

var portrait_btn: Button
var talent_drawer: PanelContainer
var talent_title: Label
var talent_sub: Label
var talent_body: VBoxContainer
var drawer_open := false
@export_range(0.05,0.25,0.01,"suffix:s") var preview_interval := 0.08
var preview_target: Node2D
var preview_wait := 0.0

func _preview_enabled() -> bool:
	return not w.online_match and not w.finished and not w.overview and not drawer_open and w.respawn<=0 and s.hero!=null and s.hero.kit in [HeroDefinition.Kit.FRANK,HeroDefinition.Kit.PHANTOM] and s.hp>s.health_cost(s.hero.skill_b) and s.silence<=0 and s.grab_time<=0 and s.cooldowns.get(s.hero.skill_b,0)<=0

var gaze_left := 0.0
var gaze_exposed := false

func _read_gaze() -> void:
	gaze_left = 0.0
	gaze_exposed = false
	if w.finished or w.overview or w.respawn>0 or not s.hero or not w.has_method("team_sees"):
		return
	for enemy in w.players_in_world():
		if enemy==w.hero or not w.living(enemy) or progress.teams.get(enemy,-1)==progress.local_team:
			continue
		var threat = enemy.get_node("Combat/Skills")
		if not threat.hero or threat.hero.kit!=HeroDefinition.Kit.MEDUSA or threat.ultimate<=0:
			continue
		if not enemy.is_visible_in_tree() or not w.team_sees(progress.local_team,enemy.position):
			continue
		var spell: AbilityDefinition = threat.hero.ultimate
		var offset: Vector2 = enemy.global_position-w.hero.global_position
		if offset.length_squared()>spell.reach*spell.reach:
			continue
		var ray := PhysicsRayQueryParameters2D.create(enemy.global_position,w.hero.global_position,1|8|32,[enemy.get_rid()])
		if not w.hero.get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
			continue
		var exposed: bool = s.get_parent().aim.dot(offset)>0
		var remaining := clampf(threat.ultimate-spell.duration+spell.interval,0,spell.interval)
		if remaining>0 and (gaze_left<=0 or (exposed and not gaze_exposed) or (exposed==gaze_exposed and remaining<gaze_left)):
			gaze_left = remaining
			gaze_exposed = exposed

var tower_exposure := 0
var tower_wait := 0.0

func _read_towers() -> void:
	tower_exposure = 0
	if w.finished or w.overview or w.respawn>0 or not w.hero.visible:
		return
	for unit in w.units:
		if unit.kind!=w.Kind.TOWER or unit.team==progress.local_team or unit.hp<=0 or not unit.visible:
			continue
		if w.can_attack(unit,w.hero):
			tower_exposure += 1

func _physics_process(delta: float) -> void:
	tower_wait -= delta
	if tower_wait<=0:
		tower_wait = 0.08
		_read_towers()
	_read_gaze()
	if not _preview_enabled():
		preview_target = null
		preview_wait = 0
		return
	preview_wait -= delta
	if preview_wait>0:
		return
	preview_wait = preview_interval
	if s.hero.kit == HeroDefinition.Kit.FRANK:
		preview_target = s.grip_candidate()
	else:
		preview_target = s.possession_candidate(s.get_parent().aim.normalized())

func _draw_candidate() -> void:
	if not is_instance_valid(preview_target) or not _preview_enabled() or not portrait_btn.visible:
		return
	if not preview_target.is_visible_in_tree() or preview_target.get("hp")<=0 or not s._visible_target(preview_target):
		return
	var pos := get_global_transform_with_canvas().affine_inverse()*preview_target.get_global_transform_with_canvas().origin
	if pos.y<66 or pos.y>size.y-117:
		return
	var tint := UI.GOLD if s.hero.kit==HeroDefinition.Kit.FRANK else UI.CYAN
	for i in 4:
		var a := PI/4+i*PI/2
		draw_arc(pos,24,a-0.29,a+0.29,8,Color("0b081d"),5,true)
		draw_arc(pos,24,a-0.29,a+0.29,8,tint,2,true)
	_draw_keycap(pos+Vector2(28,-2),"E",tint)

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if get_parent().has_node("Bottom"):
		get_parent().get_node("Bottom").hide()
	_build_interactive_ui()
	if is_instance_valid(progress) and not progress.changed.is_connected(_on_progress_changed):
		progress.changed.connect(_on_progress_changed)

func _build_interactive_ui() -> void:
	portrait_btn = Button.new()
	portrait_btn.name = "PortraitTalentButton"
	portrait_btn.flat = true
	portrait_btn.focus_mode = Control.FOCUS_NONE
	portrait_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	portrait_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	portrait_btn.tooltip_text = "Clique para abrir o menu suspenso de Talentos"
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		portrait_btn.add_theme_stylebox_override(st, empty)
	portrait_btn.pressed.connect(_toggle_talent_drawer)
	add_child(portrait_btn)

	talent_drawer = PanelContainer.new()
	talent_drawer.name = "TalentDrawer"
	talent_drawer.visible = false
	talent_drawer.mouse_filter = Control.MOUSE_FILTER_STOP
	var st_panel := StyleBoxFlat.new()
	st_panel.bg_color = Color("110c24f5")
	st_panel.border_color = Color("ffab55")
	st_panel.set_border_width_all(2)
	st_panel.set_corner_radius_all(10)
	st_panel.content_margin_left = 12
	st_panel.content_margin_right = 12
	st_panel.content_margin_top = 10
	st_panel.content_margin_bottom = 10
	talent_drawer.add_theme_stylebox_override("panel", st_panel)
	add_child(talent_drawer)

	var root_box := VBoxContainer.new()
	root_box.add_theme_constant_override("separation", 6)
	talent_drawer.add_child(root_box)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	root_box.add_child(head)

	talent_title = Label.new()
	talent_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	talent_title.add_theme_font_override("font", FONT_DISPLAY)
	talent_title.add_theme_font_size_override("font_size", 15)
	talent_title.modulate = UI.GOLD
	head.add_child(talent_title)

	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.custom_minimum_size = Vector2(26, 24)
	close_btn.pressed.connect(_close_talent_drawer)
	head.add_child(close_btn)

	talent_sub = Label.new()
	talent_sub.add_theme_font_override("font", FONT_BODY)
	talent_sub.add_theme_font_size_override("font_size", 12)
	talent_sub.modulate = UI.CYAN
	root_box.add_child(talent_sub)

	talent_body = VBoxContainer.new()
	talent_body.add_theme_constant_override("separation", 6)
	root_box.add_child(talent_body)

func _on_progress_changed() -> void:
	if drawer_open:
		_rebuild_talent_drawer()

func _toggle_talent_drawer() -> void:
	if w.finished or w.overview or w.get_node("Display/BuildMenu").visible:
		return
	drawer_open = not drawer_open
	if drawer_open:
		_rebuild_talent_drawer()
		talent_drawer.show()
		_layout_interactive()
	else:
		talent_drawer.hide()

func _close_talent_drawer() -> void:
	drawer_open = false
	if is_instance_valid(talent_drawer):
		talent_drawer.hide()

func _pick_talent(milestone: int, choice: int) -> void:
	if w.online_match:
		if w.at_base() and milestone == progress.next_choice():
			w.link.order(2, choice, milestone)
			audio.play("coin")
		_close_talent_drawer()
		return
	if progress.choose(milestone, choice):
		audio.play("coin")
		if progress.next_choice() == 0:
			_close_talent_drawer()
		else:
			_rebuild_talent_drawer()
			_layout_interactive()

func _rebuild_talent_drawer() -> void:
	if not is_instance_valid(progress):
		return
	for child in talent_body.get_children():
		child.queue_free()
	var lvl: int = progress.level()
	var next_m: int = progress.next_choice()
	talent_title.text = "TALENTOS   •   NV. %d / 15" % lvl
	var view_only: bool = w.online_match and not w.at_base()
	if next_m > 0:
		talent_sub.text = "Volte à base [F] para confirmar o talento" if view_only else "Escolha o talento do Nível %d:" % next_m
		var bonus: float = progress.rules.ascension_bonus if next_m == 15 else progress.rules.talent_bonus
		for c in progress.TALENTS.size():
			var btn := Button.new()
			btn.focus_mode = Control.FOCUS_NONE
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.custom_minimum_size = Vector2(288, 42)
			btn.disabled = view_only
			btn.text = "%s  +%d%%  —  %s" % [progress.TALENTS[c], roundi(bonus * 100), TALENT_DESC[c]]
			btn.add_theme_font_override("font", FONT_BODY)
			btn.add_theme_font_size_override("font_size", 12)
			var st := StyleBoxFlat.new()
			st.bg_color = Color("21193b")
			st.border_color = TALENT_COLORS[c]
			st.set_border_width_all(1)
			st.border_width_left = 4
			st.set_corner_radius_all(6)
			st.content_margin_left = 10
			st.content_margin_right = 8
			btn.add_theme_stylebox_override("normal", st)
			var hover := st.duplicate()
			hover.bg_color = Color("322457")
			btn.add_theme_stylebox_override("hover", hover)
			btn.pressed.connect(_pick_talent.bind(next_m, c))
			talent_body.add_child(btn)
	else:
		var upcoming := 0
		for m in progress.MILESTONES:
			if not progress.talents.has(m):
				upcoming = m
				break
		talent_sub.text = "Próximo talento disponível no Nível %d" % upcoming if upcoming > 0 else "Todos os talentos da partida escolhidos!"

	var sep := HSeparator.new()
	talent_body.add_child(sep)

	var strip := HBoxContainer.new()
	strip.add_theme_constant_override("separation", 5)
	for m in TALENT_MILESTONES:
		var pill := PanelContainer.new()
		pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var pst := StyleBoxFlat.new()
		pst.set_corner_radius_all(5)
		pst.set_border_width_all(1)
		pst.content_margin_left = 4
		pst.content_margin_right = 4
		pst.content_margin_top = 3
		pst.content_margin_bottom = 3
		var lbl := Label.new()
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_override("font", FONT_BODY)
		lbl.add_theme_font_size_override("font_size", 10)
		if m == 12:
			pst.bg_color = Color("2b1b4a") if lvl >= 12 else Color("171229")
			pst.border_color = UI.GOLD if lvl >= 12 else Color("4a3d66")
			lbl.text = "Nv.12\nULT"
			lbl.modulate = UI.GOLD if lvl >= 12 else Color("8579a3")
		elif progress.talents.has(m):
			var chosen: int = int(progress.talents[m])
			pst.bg_color = Color("192d2b")
			pst.border_color = TALENT_COLORS[chosen]
			lbl.text = "Nv.%d\n%s" % [m, progress.TALENTS[chosen].left(5)]
			lbl.modulate = TALENT_COLORS[chosen]
		elif m == next_m:
			pst.bg_color = Color("36274f")
			pst.border_color = UI.GOLD
			lbl.text = "Nv.%d\n!" % m
			lbl.modulate = UI.GOLD
		else:
			pst.bg_color = Color("151126")
			pst.border_color = Color("3c3252")
			lbl.text = "Nv.%d\n—" % m
			lbl.modulate = Color("7b7096")
		pill.add_theme_stylebox_override("panel", pst)
		pill.add_child(lbl)
		strip.add_child(pill)
	talent_body.add_child(strip)

func _layout_interactive() -> void:
	if not is_instance_valid(portrait_btn):
		return
	var show_controls: bool = level > 0 and s.hero != null and not w.finished and not w.overview and not w.get_node("Display/BuildMenu").visible
	portrait_btn.visible = show_controls
	portrait_btn.position = Vector2(14, size.y - 114)
	portrait_btn.size = Vector2(138, 102)
	if drawer_open:
		if not show_controls:
			_close_talent_drawer()
		else:
			talent_drawer.reset_size()
			var dw := maxf(312.0, talent_drawer.size.x)
			var dh := talent_drawer.size.y
			talent_drawer.size.x = dw
			talent_drawer.position = Vector2(14, size.y - 122 - dh)

func _notice(caption: String, tint: Color, event: String) -> void:
	banner = caption
	banner_color = tint
	life = 2.2
	audio.play(event)

func _process(delta: float) -> void:
	if not s.hero:
		return
	var team: int = progress.local_team
	var now: int = progress.level()
	respawn_duration = maxf(respawn_duration,w.respawn) if w.respawn>0 else 0.0
	var balance: int = progress.wallets[w.hero]
	if now > level and level > 0:
		_notice("ULTIMATE LIBERADA" if now == 12 else "NÍVEL  %d" % now, UI.GOLD, "coin")
		if drawer_open:
			_rebuild_talent_drawer()
	elif gold >= 0 and balance > gold:
		gained = (gained if gold_time > 0.55 else 0) + balance - gold
		gold_time = 1.2
		audio.play("coin")
	elif gold >= 0 and balance < gold:
		audio.play("buy")
	if not moon and w.blood_moon_active:
		_notice("RITUAL SOLAR" if w.egyptian else "LUA DE SANGUE", Color("ff7b82"), "blood_moon")
	for i in 2:
		if level > 0 and w.towers(i) < towers[i]:
			_notice("TORRE ALIADA PERDIDA" if team == i else "TORRE INIMIGA DESTRUÍDA", TEAMS[1 - i], "tower")
		towers[i] = w.towers(i)
	moon = w.blood_moon_active
	gold = balance
	level = now
	life = maxf(0, life - delta)
	time += delta
	gold_time = maxf(0, gold_time - delta)
	var attack: float = s.get_parent().remaining
	attack_duration = maxf(attack_duration, attack) if attack > 0 else 0.0
	for i in 3:
		var left: float = s.cooldowns.get(s.slots[i], 0.0)
		ready_glow[i] = maxf(0, ready_glow[i] - delta)
		if left > 0:
			cooldown_totals[i] = maxf(cooldown_totals[i], left)
		elif cooldown_totals[i] > 0:
			cooldown_totals[i] = 0.0
			ready_glow[i] = 0.45
	hp_tail = maxf(float(s.hp) / s.maximum, move_toward(hp_tail, 0, delta * 0.55))
	_layout_interactive()
	queue_redraw()

func _text(x: float, y: float, caption: String, ink: Color, px := 14, width := -1.0, align := HORIZONTAL_ALIGNMENT_LEFT, display := false) -> void:
	var font: Font = FONT_DISPLAY if display else FONT_BODY
	if width > 0:
		while px > 9 and font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > width:
			px -= 1
	draw_string_outline(font, Vector2(x,y), caption, align, width, px, 3, Color("080617bf"))
	draw_string(font, Vector2(x, y), caption, align, width, px, ink)

func _bar(x: float, y: float, length: float, h: float, fraction: float, tint: Color) -> void:
	draw_rect(Rect2(x, y, length, h), Color("28213d"))
	draw_rect(Rect2(x, y, length * clampf(fraction, 0, 1), h), tint)

func _slanted_bar(x: float, y: float, length: float, h: float, skew: float, fraction: float, bg: Color, fill: Color, tail := -1.0, tail_col := UI.GOLD) -> void:
	var full := PackedVector2Array([
		Vector2(x, y),
		Vector2(x + length, y),
		Vector2(x + length - skew, y + h),
		Vector2(x, y + h),
	])
	draw_colored_polygon(full, bg)
	if tail > fraction and tail > 0.0:
		var tw := length * clampf(tail, 0, 1)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, y),
			Vector2(x + tw, y),
			Vector2(x + maxf(0.0, tw - skew), y + h),
			Vector2(x, y + h),
		]), Color(tail_col, 0.72))
	var fw := length * clampf(fraction, 0, 1)
	if fw > 0.5:
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, y),
			Vector2(x + fw, y),
			Vector2(x + maxf(0.0, fw - skew * clampf(fraction, 0, 1)), y + h),
			Vector2(x, y + h),
		]), fill)
		var bevel := skew * fw / length
		draw_colored_polygon(PackedVector2Array([
			Vector2(x,y+h*0.52),Vector2(x+fw-bevel*0.52,y+h*0.52),
			Vector2(x+fw-bevel,y+h),Vector2(x,y+h)]),Color("080e3042"))
		draw_line(Vector2(x, y + 1), Vector2(x + fw, y + 1), Color(1, 1, 1, 0.35), 1.0)
	var border := PackedVector2Array([full[0], full[1], full[2], full[3], full[0]])
	draw_polyline(border, Color("6c5b8f"), 1.4, true)

func _hex_stroke(pts: PackedVector2Array, col: Color, width := 2.0) -> void:
	var closed := PackedVector2Array(pts)
	closed.append(pts[0])
	draw_polyline(closed, col, width, true)

func _draw_keycap(pos: Vector2, label: String, accent: Color, active := true) -> void:
	var w_pill := maxf(22.0, label.length() * 8.0 + 10.0)
	var rect := Rect2(pos.x - w_pill * 0.5, pos.y - 9.0, w_pill, 17.0)
	draw_rect(rect, Color("0c0819f2"))
	draw_rect(rect, Color(accent, 0.9 if active else 0.4), false, 1.4)
	_text(rect.position.x, rect.position.y + 13.0, label, Color.WHITE if active else Color("988eb3"), 11, w_pill, HORIZONTAL_ALIGNMENT_CENTER, true)

func _draw_hero_frame(team: int, tint: Color, hp: float, pulse: float) -> void:
	var p_center := Vector2(68, size.y - 60)
	var wing_y := size.y - 62

	# Angled stats wing behind the right side of the portrait (HotS style)
	var wing := PackedVector2Array([
		Vector2(98, wing_y - 3),
		Vector2(320, wing_y - 3),
		Vector2(304, size.y - 12),
		Vector2(88, size.y - 12),
	])
	draw_colored_polygon(wing, Color("110c22ea"))
	var wing_outline := PackedVector2Array([wing[0], wing[1], wing[2], wing[3], wing[0]])
	draw_polyline(wing_outline, Color("5a497d"), 1.8, true)

	# Upper shoulder bevel for talent medallion + hero name
	var shoulder := PackedVector2Array([
		Vector2(94, wing_y - 34),
		Vector2(294, wing_y - 34),
		Vector2(314, wing_y - 3),
		Vector2(98, wing_y - 3),
	])
	draw_colored_polygon(shoulder, Color("17112ee0"))
	draw_polyline(PackedVector2Array([shoulder[0], shoulder[1], shoulder[2]]), Color("6d5991"), 1.4, true)

	# HP Bar (HotS vibrant emerald / crimson low HP, segmented)
	var hp_col := Color("33d976") if hp > 0.25 else Color("ff4763")
	_slanted_bar(116, wing_y + 4, 194, 21, 9.0, hp, Color("1d1630"), hp_col, hp_tail, UI.GOLD)
	for mark in range(1, 10):
		var cut := 116.0 + 19.4 * mark
		draw_line(Vector2(cut, wing_y + 5), Vector2(cut - 3.5, wing_y + 24), Color("09061688"), 1.0)
	var health_text := "%d / %d" % [s.hp,s.maximum]
	if s.shield>0:
		var protection := clampf(float(s.shield)/s.maximum,0,1)
		draw_rect(Rect2(118,wing_y+5,190*protection,3),UI.GOLD)
		_text(120,wing_y+20,health_text,Color.WHITE,13,126,HORIZONTAL_ALIGNMENT_CENTER,true)
		draw_rect(Rect2(247,wing_y+8,49,15),Color("251631dd"))
		_text(247,wing_y+20,"+%d" % s.shield,UI.GOLD,12,49,HORIZONTAL_ALIGNMENT_CENTER,true)
	else:
		_text(122,wing_y+19,health_text,Color.WHITE,13,180,HORIZONTAL_ALIGNMENT_CENTER,true)

	# XP Bar directly below HP bar (HotS angled secondary bar)
	var step: int = progress.rules.xp_step
	var xp_frac := 1.0 if level >= 15 else float(progress.xp[team] % step) / maxf(1.0, float(step))
	_slanted_bar(116, wing_y + 29, 184, 14, 7.0, xp_frac, Color("1b1530"), Color("7f5eff"))
	var xp_txt := "NÍVEL MÁXIMO" if level >= 15 else "XP  %d / %d" % [progress.xp[team] % step, step]
	_text(122, wing_y + 40, xp_txt, Color("eee6ff"), 10, 170, HORIZONTAL_ALIGNMENT_CENTER)

	# Hero Name & Talent click cue on upper bevel
	_text(154, wing_y - 16, s.hero.hero_name.to_upper(), UI.PALE, 14, 138, HORIZONTAL_ALIGNMENT_LEFT, true)
	var has_talent: bool = progress.next_choice() > 0
	var cue_txt := "TALENTO PRONTO!" if has_talent else "Talentos (%d/4)" % progress.talents.size()
	_text(154, wing_y - 5, cue_txt, UI.GOLD if has_talent else Color("a99cc4"), 10, 142)

	# Flat-top hexagonal portrait frame (HotS signature bottom-left silhouette!)
	var hex_shadow := Icons.hex_points(p_center + Vector2(0, 2), 53.0, true)
	draw_colored_polygon(hex_shadow, Color("060410cc"))
	var hex_outer := Icons.hex_points(p_center, 50.0, true)
	draw_colored_polygon(hex_outer, Color("2e2447"))
	var hex_inner := Icons.hex_points(p_center, 44.0, true)
	draw_colored_polygon(hex_inner, Color("120c22"))
	draw_texture_rect(TEX_FLARE, Rect2(p_center - Vector2(44, 44), Vector2(88, 88)), false, Color(tint, 0.25))
	# Portrait fits cleanly inside the inner hex (apothem = 38.1px, 54x54 half-diag = 38.1px)
	draw_texture_rect(UI.PORTRAITS[s.hero.kit], Rect2(p_center - Vector2(27, 27), Vector2(54, 54)), false)
	# Crisp metallic bevel + team trim + hover highlight
	var hover_portrait := portrait_btn.is_hovered() or drawer_open
	_hex_stroke(Icons.hex_points(p_center, 45.0, true), Color("1f1836"), 5.0)
	_hex_stroke(hex_outer, UI.GOLD if hover_portrait else tint, 2.4 if hover_portrait else 2.0)
	_hex_stroke(hex_inner, Color(UI.GOLD if has_talent else tint, 0.65), 1.4)

	# Level badge tucked on bottom edge of the hero portrait hex
	var lvl_rect := Rect2(p_center.x - 24, p_center.y + 34, 48, 17)
	draw_rect(lvl_rect, Color("120d26f6"))
	draw_rect(lvl_rect, UI.GOLD, false, 1.5)
	_text(lvl_rect.position.x, lvl_rect.position.y + 13, "NV. %d" % level, UI.GOLD, 11, 48, HORIZONTAL_ALIGNMENT_CENTER, true)

	# Glowing Talent Medallion on portrait's upper-right shoulder (HotS style)
	var med := Vector2(126, size.y - 84)
	if has_talent:
		draw_circle(med, 21.0 + 3.0 * pulse, Color(UI.GOLD, 0.22 + 0.18 * pulse))
	draw_circle(med, 18.0, Color("191230"))
	draw_arc(med, 18.0, 0, TAU, 28, UI.GOLD if (has_talent or drawer_open) else Color("77659c"), 2.2, true)
	if has_talent:
		draw_arc(med, 14.0, time * 2.0, time * 2.0 + PI * 1.3, 20, UI.CYAN, 2.0, true)
		_text(med.x - 12, med.y + 7, "!", UI.GOLD, 20, 24, HORIZONTAL_ALIGNMENT_CENTER, true)
	else:
		var count_txt := "▲" if drawer_open else "%d/4" % progress.talents.size()
		_text(med.x - 15, med.y + 5, count_txt, UI.PALE, 11, 30, HORIZONTAL_ALIGNMENT_CENTER, true)

# O olhar da Medusa resolve no primeiro pulso. A duração restante é do controle no alvo.
func _active_seconds(slot: int) -> float:
	if slot == 2:
		if s.hero.kit == HeroDefinition.Kit.MEDUSA:
			return clampf(s.ultimate-s.hero.ultimate.duration+s.hero.ultimate.interval,0,s.ultimate)
		return s.ultimate
	if s.hero.kit == HeroDefinition.Kit.BOITATA and slot == 0:
		return s.extra.myths.zone_left
	if slot == 1:
		if s.hero.kit in [HeroDefinition.Kit.MEDUSA,HeroDefinition.Kit.YETI]:
			return s.extra.myths.zone_left
		if s.hero.kit == HeroDefinition.Kit.FRANK:
			return s.grab_time
		return s.buff
	return 0.0

func _draw_ability_hex(center: Vector2, radius: float, slot_idx: int, key_main: String, key_alt: String, hover_info: Array, pulse: float) -> void:
	var spell = s.slots[slot_idx]
	var wait: float = s.cooldowns.get(spell, 0.0)
	var locked := slot_idx == 2 and level < 12
	var invalid_floor: bool = slot_idx == 2 and s.hero.kit == HeroDefinition.Kit.FRANK and not w.hero.get_meta("on_floor", w.hero.is_on_floor())
	var stunned: bool = w.hero.get("stun") != null and w.hero.stun > 0
	var hp_cost: int = s.health_cost(spell)
	var ready_now: bool = not stunned and wait <= 0 and not locked and s.hp > hp_cost and s.silence <= 0 and not invalid_floor and w.respawn <= 0
	var fill := clampf(1.0 - wait / maxf(0.001, cooldown_totals[slot_idx]), 0, 1)
	var queued: bool = s.pending_slot == slot_idx
	var window: bool = wait > 0 and wait <= s.input_grace and not locked and not stunned and s.silence <= 0 and s.hp > hp_cost
	var active := _active_seconds(slot_idx)
	var head: int = s.extra.head if s.hero.kit == HeroDefinition.Kit.CERBERUS else 0
	var pal := Icons.palette(s.hero.kit, slot_idx, head)
	var primary: Color = pal[0]
	var bg_tint: Color = Color("261142") if locked else pal[2]

	# Pointy-top hexagon (matching HotS bottom-center ability slots!)
	var outer := Icons.hex_points(center, radius, false)
	var inner := Icons.hex_points(center, radius - 3.5, false)
	draw_colored_polygon(Icons.hex_points(center + Vector2(0, 2), radius + 2.0, false), Color("070412bb"))
	draw_colored_polygon(outer, Color("3c3059") if not locked else Color("4a2a75"))
	for i in 6:
		var j := (i+1)%6
		var shine := clampf(0.5+(center.y-(outer[i].y+outer[j].y)*0.5)/radius*0.55,0,1)
		var metal := Color("211536").lerp(primary.lightened(0.38) if ready_now else Color("ad94cf"),shine*shine)
		draw_colored_polygon(PackedVector2Array([outer[i],outer[j],inner[j],inner[i]]),metal)
	draw_colored_polygon(inner, bg_tint)
	_hex_stroke(inner,Color("110b20"),1.3)
	if ready_now:
		draw_circle(center,radius*0.71,Color(primary,0.12))

	# Ready flash glow
	var glow: float = 0.0 if music.reduced_motion else ready_glow[slot_idx]
	if glow > 0:
		draw_colored_polygon(inner, Color(primary, 0.35 * glow))

	if locked:
		# HotS-style purple locked Ultimate hex with lock icon & level ring
		var prog := clampf((level - 1) / 11.0, 0.0, 1.0)
		draw_arc(center, radius * 0.62, 0, TAU, 24, Color("7e54ba44"), 2.4, true)
		if prog > 0:
			draw_arc(center, radius * 0.62, -PI * 0.5, -PI * 0.5 + TAU * prog, 24, Color("d49eff"), 2.6, true)
		draw_texture_rect(ICO_LOCK, Rect2(center - Vector2(11, 13), Vector2(22, 22)), false, Color("e8c4ff"))
		_text(center.x - 20, center.y + 18, "Nv.12", Color("d8b8ff"), 10, 40, HORIZONTAL_ALIGNMENT_CENTER, true)
	else:
		var icon_alpha := 1.0 if ready_now or active > 0 else 0.42
		Icons.draw_icon(self, center, radius * 0.66, s.hero.kit, slot_idx, icon_alpha, 0.0 if music.reduced_motion else time, head)
		if wait > 0:
			# Dark cooldown veil + bright arc + crisp countdown seconds
			draw_colored_polygon(inner, Color(0.05, 0.03, 0.12, 0.62))
			draw_arc(center, radius - 6.5, -PI * 0.5, -PI * 0.5 + TAU * fill, 26, primary, 2.8, true)
			var cd_txt := "%.1f" % wait if wait < 10.0 else "%d" % ceili(wait)
			_text(center.x - 24, center.y + 6, cd_txt, Color.WHITE, 16, 48, HORIZONTAL_ALIGNMENT_CENTER, true)
		elif active > 0:
			draw_arc(center, radius - 5.5, 0, TAU, 26, UI.GOLD, 2.6, true)
			_text(center.x - 22, center.y - radius * 0.32, "%.1fs" % active, UI.GOLD, 11, 44, HORIZONTAL_ALIGNMENT_CENTER, true)
		elif not ready_now:
			var reason := "ATORD" if stunned else ("SILÊN" if s.silence > 0 else ("CHÃO" if invalid_floor else ("HP" if s.hp <= hp_cost else "")))
			if reason != "":
				draw_colored_polygon(inner, Color(0.08, 0.03, 0.1, 0.52))
				_text(center.x - 24, center.y + 5, reason, Color("ff8c9e"), 10, 48, HORIZONTAL_ALIGNMENT_CENTER, true)

	# Health cost tiny pill on top if applicable
	if not locked and hp_cost > 0 and wait <= 0:
		_text(center.x - 20, center.y - radius + 12, "-%d" % hp_cost, Color("ff9eb0"), 10, 40, HORIZONTAL_ALIGNMENT_CENTER, true)

	# Outer border highlight (gold if queued/grace/active, vibrant hero accent if ready)
	var rim := UI.GOLD if (queued or window or active > 0 or (slot_idx == 2 and ready_now)) else (primary if ready_now else Color("6a5c8a"))
	_hex_stroke(outer, rim, 2.6 if (queued or active > 0 or slot_idx == 2) else 2.0)
	if ready_now and active <= 0 and not music.reduced_motion and slot_idx == 2:
		_hex_stroke(Icons.hex_points(center, radius + 2.0, false), Color(UI.GOLD, 0.25 + 0.2 * pulse), 1.6)

	if queued:
		draw_rect(Rect2(center.x-18,center.y-13,36,9),Color("100921"))
		_text(center.x-18,center.y-5,"FILA",UI.GOLD,9,36,HORIZONTAL_ALIGNMENT_CENTER,true)

	# Keycap badges (HotS bottom-left primary key + optional mouse alt)
	_draw_keycap(center + Vector2(-radius * 0.52, radius * 0.72), key_main, rim, ready_now or active > 0)
	if active > 0 and not locked:
		var span: float = maxf(active,spell.duration)
		if slot_idx == 2 and s.hero.kit == HeroDefinition.Kit.MEDUSA:
			span = spell.interval
		var bar := Rect2(center.x-5,center.y+radius*0.42,23,3)
		draw_rect(bar.grow(1),Color("130922"))
		bar.size.x *= active/span
		draw_rect(bar,UI.GOLD)

	# Hover registration
	if get_local_mouse_position().distance_to(center) <= radius + 2.0:
		var state := "Desbloqueia no Nível 12" if locked else ("Recarga: %.1f s" % wait if wait > 0 else ("Pronta" if ready_now else "Indisponível"))
		if active > 0:
			state = "Em uso %.1f s" % active + ("  •  Recarga %.1f s" % wait if wait > 0 else "")
		elif ready_now:
			state = "Pronta  •  Recarga base %.1f s" % spell.cooldown
			if hp_cost > 0:
				state += "  •  %d PV" % hp_cost
		elif not locked and wait <= 0:
			if stunned:
				state = "Herói atordoado"
			elif s.silence > 0:
				state = "Herói silenciado"
			elif invalid_floor:
				state = "Pouse para usar esta habilidade"
			elif w.respawn > 0:
				state = "Aguarde o renascimento"
			else:
				state = "Vida insuficiente"
		if ready_now and slot_idx==1 and _preview_enabled():
			if is_instance_valid(preview_target):
				state = "Alvo marcado  •  E para agarrar" if s.hero.kit==HeroDefinition.Kit.FRANK else "Alvo marcado  •  E para possuir"
			else:
				state = "Aproxime-se de um inimigo" if s.hero.kit==HeroDefinition.Kit.FRANK else "Procure uma tropa inimiga visível"
		if queued:
			state = "Comando recebido  •  Aguardando recarga"
		var keys := key_main + (" / " + key_alt if key_alt != "" else "")
		hover_info.append([center, "%s  [%s]" % [spell.title, keys], state, rim])

func _draw_passive_hex(center: Vector2, radius: float, hover_info: Array) -> void:
	var head: int = s.extra.head if s.hero.kit == HeroDefinition.Kit.CERBERUS else 0
	var pal := Icons.palette(s.hero.kit, Icons.SLOT_PASSIVE, head)
	var primary: Color = pal[0]
	var outer := Icons.hex_points(center, radius, false)
	var inner := Icons.hex_points(center, radius - 3.5, false)
	draw_colored_polygon(Icons.hex_points(center + Vector2(0, 2), radius + 2.0, false), Color("070412bb"))
	draw_colored_polygon(outer, Color("3c3059"))
	draw_colored_polygon(inner, pal[2])
	Icons.draw_icon(self, center, radius * 0.66, s.hero.kit, Icons.SLOT_PASSIVE, 1.0, 0.0 if music.reduced_motion else time, head)

	var detail := "Passiva ativa"
	if s.hero.kit == HeroDefinition.Kit.CERBERUS:
		detail = "Cabeça: " + s.extra.ELEMENTS[s.extra.head]
	elif s.hero.kit == HeroDefinition.Kit.BANSHEE:
		detail = "Ressonância: %d / %d" % [s.extra.resonance, s.hero.resonance_hits]
		for k in s.hero.resonance_hits:
			var pip := center + Vector2((k - 1) * 9.0, radius * 0.56)
			draw_circle(pip, 3.0, UI.GOLD if k < s.extra.resonance else Color("4a3c66"))
	elif s.hero.kit in [HeroDefinition.Kit.FRANK, HeroDefinition.Kit.SACI, HeroDefinition.Kit.JACK, HeroDefinition.Kit.TAURUS]:
		detail = "Carga: %d%%" % floori(s.charge * 100)
		if s.charge > 0:
			draw_arc(center, radius - 5.5, -PI * 0.5, -PI * 0.5 + TAU * minf(1.0, s.charge), 24, UI.GOLD, 2.6, true)
			if s.charge > 1.0:
				draw_arc(center, radius - 5.5, -PI * 0.5, -PI * 0.5 + TAU * minf(1.0, s.charge - 1.0), 24, UI.CYAN, 2.6, true)

	_hex_stroke(outer, primary, 2.0)
	_draw_keycap(center + Vector2(0, radius * 0.78), "P", primary, true)
	if get_local_mouse_position().distance_to(center) <= radius + 2.0:
		hover_info.append([center, "%s  [Passiva]" % s.hero.passive, detail, primary])

func _draw_wing_attack(center: Vector2, radius: float, hover_info: Array) -> void:
	var combat = s.get_parent()
	var left: float = combat.remaining
	var fill := 1.0 - left / maxf(0.001, attack_duration) if left > 0 else 1.0
	var head: int = s.extra.head if s.hero.kit == HeroDefinition.Kit.CERBERUS else 0
	var pal := Icons.palette(s.hero.kit, Icons.SLOT_ATTACK, head)
	var primary: Color = pal[0]
	var outer := Icons.hex_points(center, radius, false)
	var inner := Icons.hex_points(center, radius - 3.0, false)
	draw_colored_polygon(outer, Color("382d52"))
	draw_colored_polygon(inner, pal[2])
	Icons.draw_icon(self, center, radius * 0.66, s.hero.kit, Icons.SLOT_ATTACK, 1.0 if left <= 0 else 0.5, 0.0 if music.reduced_motion else time, head)
	if left > 0:
		draw_arc(center, radius - 4.5, -PI * 0.5, -PI * 0.5 + TAU * fill, 20, primary, 2.2, true)
	var controls = combat.get_node_or_null("Input")
	var waiting: bool = controls!=null and controls.get("pending_attack")!=null and controls.pending_attack>=Engine.get_physics_frames()
	_hex_stroke(outer,UI.CYAN if waiting else (primary if left<=0 else Color("685b85")),2.8 if waiting else 1.8)
	_draw_keycap(center + Vector2(0, radius * 0.82), "LMB", primary, left <= 0)
	if get_local_mouse_position().distance_to(center) <= radius + 2.0:
		var st := "Pronto" if left <= 0 else "Recarga: %.1f s" % (ceilf(left * 10) / 10)
		hover_info.append([center, "%s  [Clique Esq.]" % s.hero.attack_name, st, primary])

func _draw_wing_recall(center: Vector2, radius: float, hover_info: Array, pulse: float) -> void:
	# Substitui a runa B do HotS pela representação visual do Teleporte de volta à base [F]
	var recalling: bool = w.recall > 0
	var in_base: bool = w.at_base()
	var rim := UI.GOLD if in_base else (UI.CYAN if recalling else Color("67d4ff"))
	var outer := Icons.hex_points(center, radius, false)
	var inner := Icons.hex_points(center, radius - 3.0, false)
	if recalling:
		draw_colored_polygon(Icons.hex_points(center, radius + 3.0 + 2.0 * pulse, false), Color(UI.CYAN, 0.28))
	draw_colored_polygon(outer, Color("342d57"))
	draw_colored_polygon(inner, Color("141733") if not in_base else Color("2b1e14"))
	Icons.draw_icon(self, center, radius * 0.7, s.hero.kit, Icons.SLOT_RECALL, 1.0, time if not music.reduced_motion else 0.0, 0)
	if recalling:
		var ratio := clampf(w.recall / maxf(0.01, w.rules.recall_seconds), 0.0, 1.0)
		draw_arc(center, radius - 4.5, -PI * 0.5, -PI * 0.5 + TAU * ratio, 26, UI.CYAN, 3.0, true)
		_text(center.x - 18, center.y + 5, "%.1f" % maxf(0.0, w.rules.recall_seconds - w.recall), Color.WHITE, 13, 36, HORIZONTAL_ALIGNMENT_CENTER, true)
	elif in_base:
		_text(center.x - 20, center.y - radius + 11, "LOJA", UI.GOLD, 9, 40, HORIZONTAL_ALIGNMENT_CENTER, true)
	_hex_stroke(outer, rim, 2.4 if (recalling or in_base) else 2.0)
	_draw_keycap(center + Vector2(0, radius * 0.82), "F", rim, true)
	if get_local_mouse_position().distance_to(center) <= radius + 2.0:
		var title := "Loja da Base  [F]" if in_base else "Teleporte à Base  [F]"
		var st := "Pressione F para abrir a HELLSHOP" if in_base else ("Canalizando: %.1f s" % maxf(0.0, w.rules.recall_seconds - w.recall) if recalling else "Segure F para teleportar à base")
		hover_info.append([center, title, st, rim])

func _draw_ability_dock(cx: float, pulse: float) -> void:
	var dock_y := size.y - 54.0
	# HotS-style beveled dark obsidian-purple ability chassis
	var chassis := PackedVector2Array([
		Vector2(cx - 216, dock_y + 18),
		Vector2(cx - 196, dock_y - 26),
		Vector2(cx - 144, dock_y - 34),
		Vector2(cx + 144, dock_y - 34),
		Vector2(cx + 196, dock_y - 26),
		Vector2(cx + 216, dock_y + 18),
		Vector2(cx + 198, size.y - 8),
		Vector2(cx - 198, size.y - 8),
	])
	draw_colored_polygon(chassis, Color("100b21ee"))
	var outline := PackedVector2Array(chassis)
	outline.append(chassis[0])
	draw_polyline(outline, Color("5a497f"), 2.0, true)
	# Subtle golden/cyan accent line across top center of dock
	draw_line(Vector2(cx - 134, dock_y - 33), Vector2(cx + 134, dock_y - 33), Color("ffab5599"), 1.6)

	var hover_info := []
	_draw_wing_attack(Vector2(cx - 182, dock_y + 6), 22.0, hover_info)
	_draw_ability_hex(Vector2(cx - 112, dock_y - 2), 31.0, 0, "Q", "M3", hover_info, pulse)
	_draw_ability_hex(Vector2(cx - 38, dock_y - 2), 31.0, 1, "E", "RMB", hover_info, pulse)
	_draw_ability_hex(Vector2(cx + 38, dock_y - 4), 33.0, 2, "ESP", "", hover_info, pulse)
	_draw_passive_hex(Vector2(cx + 112, dock_y - 2), 30.0, hover_info)
	_draw_wing_recall(Vector2(cx + 182, dock_y + 6), 23.0, hover_info, pulse)

	# Non-blocking hover tooltip above hovered hex slot
	if not drawer_open and w.respawn<=0 and hover_info.size() > 0:
		var info: Array = hover_info[0]
		var pos: Vector2 = info[0]
		var tip_w := 224.0
		var tip_h := 42.0
		var tx := clampf(pos.x - tip_w * 0.5, 16.0, size.x - tip_w - 16.0)
		var ty := dock_y - (174.0 if w.recall > 0 else 126.0)
		var tip_rect := Rect2(tx, ty, tip_w, tip_h)
		draw_rect(tip_rect, Color("100c22f4"))
		draw_rect(tip_rect, info[3], false, 1.5)
		_text(tx + 8, ty + 18, info[1], info[3], 12, tip_w - 16, HORIZONTAL_ALIGNMENT_CENTER, true)
		_text(tx + 8, ty + 34, info[2], UI.PALE, 11, tip_w - 16, HORIZONTAL_ALIGNMENT_CENTER)

func _item_card(item: HellItem, anchor: Vector2) -> void:
	var bag = s.inventory
	var enabled: bool = bag.active(item)
	var accent := UI.GOLD if item.exclusive_to != &"" else Color("8edcff")
	var body := item.description.strip_edges()
	var body_size := FONT_BODY.get_multiline_string_size(body,HORIZONTAL_ALIGNMENT_LEFT,238,13)
	var height := maxf(88,body_size.y+65)
	var box := Rect2(anchor.x-276,anchor.y-height-28,262,height)
	var p := box.position
	draw_rect(box.grow(3),Color("080413b8"))
	draw_rect(box,Color("140f27fa"))
	draw_rect(box,Color("655285"),false,1.4)
	draw_line(p,p+Vector2(box.size.x,0),accent,2)
	draw_texture_rect(item.icon,Rect2(p+Vector2(10,7),Vector2(24,24)),false)
	_text(p.x+42,p.y+24,item.title,accent,15,209,HORIZONTAL_ALIGNMENT_LEFT,true)
	draw_multiline_string(FONT_BODY,p+Vector2(12,35+FONT_BODY.get_ascent(13)),body,HORIZONTAL_ALIGNMENT_LEFT,238,13,-1,UI.PALE)
	var footer := "Revenda na base  •  %d ouro (%d%%)" % [bag.refund(item),bag.percent()]
	if not enabled:
		footer = "Inativo  •  Exclusivo de %s" % item.exclusive_to
	_text(p.x+12,box.end.y-10,footer,UI.GOLD if enabled else Color("ff93aa"),12,238)

func _draw_inventory_dock(wide: float) -> void:
	# Tucked neatly below the bottom-right Minimap (234px wide)
	var x := wide - 248.0
	var y := size.y - 72.0
	var panel := Rect2(x, y, 234.0, 60.0)
	draw_rect(panel, Color("100c22ea"))
	draw_rect(panel, Color("5a497f"), false, 1.5)
	draw_line(Vector2(x, y), Vector2(x + 234.0, y), Color("ffab5588"), 1.5)

	draw_texture_rect(ICO_COINS, Rect2(x + 7, y + 4, 15, 15), false, UI.GOLD)
	_text(x + 25, y + 16, "%d ouro" % gold, UI.GOLD, 13, 82, HORIZONTAL_ALIGNMENT_LEFT, true)
	if gold_time > 0 and not w.overview:
		var gy := y - 10.0 if music.reduced_motion else y - 10.0 - 16.0 * (1.2 - gold_time)
		draw_rect(Rect2(x, gy - 16, 86, 21), Color(UI.INK, minf(0.92, gold_time * 3)))
		_text(x + 2, gy, "+%d ouro" % gained, Color(UI.GOLD, minf(1.0, gold_time * 3)), 12, 82, HORIZONTAL_ALIGNMENT_CENTER, true)

	var hint_right := "Tab Builds · T Herói" if not w.has_method("trade") else "Tab Builds · G Tal."
	_text(x + 108, y + 16, hint_right, Color("bfb4db"), 10, 119, HORIZONTAL_ALIGNMENT_RIGHT)

	var bag = s.inventory
	for i in 6:
		var rect := Rect2(x + 7 + i * 37.0, y + 23, 33, 32)
		draw_rect(rect, Color("1e1830"))
		draw_rect(rect, Color("665885") if i < bag.slots.size() else Color("43385c"), false, 1.2)
		if i < bag.slots.size():
			var item: HellItem = bag.slots[i]
			var hover := rect.has_point(get_local_mouse_position()) and not drawer_open and portrait_btn.visible
			var edge := UI.GOLD if item.exclusive_to != &"" else Color("9b89c8")
			draw_texture_rect(item.icon,rect.grow(-2),false,Color.WHITE if bag.active(item) else Color("777387"))
			draw_rect(rect,Color.WHITE if hover else edge,false,2 if hover else 1)
			if hover:
				_item_card(item,Vector2(x,y))
		else:
			_text(rect.position.x, y + 44, "+", Color("6f6487"), 15, 33, HORIZONTAL_ALIGNMENT_CENTER)

func _draw() -> void:
	if level == 0 or not s.hero:
		return
	var team: int = progress.local_team
	var tint: Color = TEAMS[team]
	var wide := size.x
	var cx := wide * 0.5
	var base := size.y - 96.0
	var hp: float = float(s.hp) / s.maximum
	var pulse := 0.5 if music.reduced_motion else 0.5 + 0.5 * sin(time * 4.0)

	if hp < 0.25 and hp > 0 and not w.finished:
		draw_rect(Rect2(0, 0, wide, size.y), Color(1, 0.15, 0.24, 0.18 + 0.2 * pulse), false, 4)

	_draw_candidate()

	# Top bar
	draw_rect(Rect2(0, 0, wide, 35), Color("0e0b1af0"))
	draw_line(Vector2(0, 34), Vector2(wide, 34), Color("4f3c63"))
	_text(20, 23, "ONDA  %02d" % w.wave, UI.PALE, 14, -1, HORIZONTAL_ALIGNMENT_LEFT, true)
	_text(116, 23, "Próxima em %d s" % ceili(w.countdown), Color("b1a8cc"), 13)
	for side in 2:
		var dir := -1.0 if side == 0 else 1.0
		var ink: Color = TEAMS[side]
		var panel := PackedVector2Array([Vector2(cx+dir*56,0),Vector2(cx+dir*236,0),
			Vector2(cx+dir*215,32),Vector2(cx+dir*47,32)])
		draw_colored_polygon(panel,Color("15132b").lerp(ink,0.18))
		draw_line(panel[1],panel[2],ink,1.5,true)
		var badge := Vector2(cx+dir*76,16)
		var gem := Icons.hex_points(badge,17,false)
		draw_colored_polygon(gem,Color("100d21"))
		_hex_stroke(gem,ink,1.7)
		var lv: int = progress.level(side)
		_text(badge.x-15,22,str(lv),Color.WHITE,16,30,HORIZONTAL_ALIGNMENT_CENTER,true)
		var step: int = maxi(1,progress.rules.xp_step)
		var fraction := 1.0 if lv >= 15 else float(progress.xp[side]%step)/step
		var start := Vector2(cx+dir*96,30)
		draw_line(start,start+Vector2(dir*116,0),Color("090820"),3)
		draw_line(start,start+Vector2(dir*116*fraction,0),ink,3)
		var towers_x := cx+dir*154
		_text(towers_x-62,21,"Topo %d   Inf. %d" % [w.towers(side,0),w.towers(side,1)],ink,13,124,HORIZONTAL_ALIGNMENT_CENTER,true)
	var clock_poly := PackedVector2Array([
		Vector2(cx - 56, 0),
		Vector2(cx + 56, 0),
		Vector2(cx + 46, 35),
		Vector2(cx - 46, 35),
	])
	draw_colored_polygon(clock_poly, Color("261e3d"))
	draw_polyline(PackedVector2Array([clock_poly[0], clock_poly[3], clock_poly[2], clock_poly[1]]), Color("7a619e"), 1.4, true)
	_text(cx - 51, 24, get_parent()._clock(w.elapsed), Color.WHITE, 18, 102, HORIZONTAL_ALIGNMENT_CENTER, true)

	var caption := "M   Visão geral     •     Esc   Menu"
	if w.online_match:
		caption = "M   Visão geral     •     Esc   Sair"
	var caption_ink := Color("cfc4e6")
	if moon or w.blood_moon_warning:
		var event_name := "Ritual Solar" if w.egyptian else "Lua de Sangue"
		var left := ceili(w.blood_moon_timer)
		caption = "%s em %d s" % [event_name,left]
		if moon:
			caption = "%s  •  Magia +%d%%  •  %d s" % [event_name,roundi(w.rules.blood_moon_bonus*100),left]
		caption_ink = UI.GOLD if w.egyptian else Color("ff8d9d")
		var duration: float = w.rules.blood_moon_duration if moon else w.rules.blood_moon_warning
		var progress_left := clampf(w.blood_moon_timer/maxf(0.01,duration),0,1)
		_bar(wide-284,29,220,3,progress_left if moon else 1-progress_left,caption_ink)
	_text(wide-308,23,caption,caption_ink,13,244,HORIZONTAL_ALIGNMENT_RIGHT)

	# Bottom HotS-inspired HELLAWIN HUD clusters
	_draw_hero_frame(team, tint, hp, pulse)
	_draw_ability_dock(cx, pulse)
	_draw_inventory_dock(wide)

	if w.finished or w.overview:
		return
	if w.respawn>0:
		_draw_respawn(cx,base)
		return
	if w.respawn <= 0:
		_statuses(cx, base)
		if tower_exposure>0 and not drawer_open and portrait_btn.visible:
			var caption_tower := "Ao alcance de 1 torre" if tower_exposure==1 else "Ao alcance de %d torres" % tower_exposure
			var alert := Vector2(20,base-31)
			draw_rect(Rect2(alert,Vector2(210,25)),Color("270f20f2"))
			draw_rect(Rect2(alert,Vector2(3,25)),Color("ff845a"))
			draw_texture_rect(ICO_SHIELD,Rect2(alert+Vector2(10,4),Vector2(16,16)),false,Color("ff9e73"))
			_text(alert.x+32,alert.y+17,caption_tower,Color("ffcca3"),13,170,HORIZONTAL_ALIGNMENT_LEFT,true)
		if gaze_left>0:
			var gaze_tint := Color("ffbb73") if gaze_exposed else Color("82f5d5")
			var instruction := "Medusa  •  Vire a mira" if gaze_exposed else "Medusa  •  Mantenha a mira afastada"
			draw_rect(Rect2(cx-146,196,292,25),Color("140d28f2"))
			draw_rect(Rect2(cx-146,196,3,25),gaze_tint)
			_text(cx-140,213,"%s  •  %.1f s" % [instruction,ceilf(gaze_left*10)/10],gaze_tint,13,280,HORIZONTAL_ALIGNMENT_CENTER,true)
		for unit in w.units:
			if unit.kind == w.Kind.CORE and unit.team != team and unit.warning > 0 and w.hero.position.distance_to(unit.marked) <= w.SLAM_RADIUS:
				_slam_warning(unit,cx)
				break
	if life > 0 and w.respawn <= 0:
		var a := minf(1, life * 3)
		var y := 125.0 if music.reduced_motion else 125 - 10 * maxf(0, life - 1.85) * 2
		draw_rect(Rect2(cx - 151, y - 22, 302, 32), Color(UI.INK, 0.95 * a))
		if music.detail > 0:
			draw_texture_rect(TEX_FLARE, Rect2(cx - 145, y - 30, 290, 50), false, Color(banner_color, 0.32 * a))
		var emblem := ICO_TROPHY
		if banner.begins_with("TORRE"):
			emblem = ICO_SHIELD
		elif banner.contains("LUA") or banner.contains("RITUAL"):
			emblem = ICO_FLAME
		draw_texture_rect(emblem, Rect2(cx - 140, y - 16, 19, 19), false, Color(banner_color, a))
		draw_line(Vector2(cx - 151, y + 10), Vector2(cx + 151, y + 10), Color(banner_color, 0.65 * a), 2)
		for side in [-1, 1]:
			var point := Vector2(cx + side * 151, y - 6)
			draw_colored_polygon(PackedVector2Array([point + Vector2.UP * 16, point + Vector2(side * 12, 0), point + Vector2.DOWN * 16]), Color(banner_color, a))
		_text(cx - 118, y, banner, Color(banner_color, a), 15, 251, HORIZONTAL_ALIGNMENT_CENTER, true)
	if w.recall > 0:
		var ratio := clampf(w.recall / w.rules.recall_seconds, 0, 1)
		draw_rect(Rect2(cx - 118, base - 50, 236, 42), Color("100e20f4"))
		draw_rect(Rect2(cx - 118, base - 50, 236, 42), Color(UI.CYAN, 0.65), false, 1.4)
		_text(cx - 108, base - 31, "Teleporte à base  •  %.1f s" % maxf(0, w.rules.recall_seconds - w.recall), UI.CYAN, 13, 216, HORIZONTAL_ALIGNMENT_CENTER, true)
		_bar(cx - 100, base - 21, 200, 6, ratio, UI.CYAN)
		draw_circle(Vector2(cx - 100 + 200 * ratio, base - 18), 4, Color.WHITE)

func _draw_respawn(cx: float, base: float) -> void:
	var center := Vector2(cx,base-48)
	var edge: Color = TEAMS[progress.local_team]
	var progress_ratio := clampf(1-w.respawn/maxf(0.01,respawn_duration),0,1)
	var block := PackedVector2Array()
	for v in [Vector2(-176,0),Vector2(-150,-32),Vector2(150,-32),Vector2(176,0),Vector2(150,32),Vector2(-150,32)]:
		block.append(center+v)
	draw_colored_polygon(block,Color("100d24f5"))
	_hex_stroke(block,edge,1.5)
	var badge := center+Vector2(-119,0)
	draw_texture_rect(UI.PORTRAITS[s.hero.kit],Rect2(badge-Vector2.ONE*15,Vector2.ONE*30),false)
	draw_arc(badge,23,0,TAU,32,Color("473955"),3,true)
	draw_arc(badge,23,-PI/2,-PI/2+TAU*progress_ratio,32,edge,3,true)
	_text(cx-85,center.y-5,"RENASCIMENTO",edge,13,155,HORIZONTAL_ALIGNMENT_LEFT,true)
	_text(cx+70,center.y-4,"%d s" % ceili(w.respawn),Color.WHITE,17,64,HORIZONTAL_ALIGNMENT_RIGHT,true)
	_bar(cx-85,center.y+1,219,3,progress_ratio,edge)
	_text(cx-85,center.y+20,"Você voltará à base com vida cheia",UI.PALE,12,220)

func _slam_warning(core,cx: float) -> void:
	var immobile: bool = w.hero.rooted>0 or (w.hero.get("stun")!=null and w.hero.stun>0)
	var remaining := clampf(core.warning/maxf(w.rules.warning_time,0.01),0,1)
	var accent := Color("ff8260") if remaining>0.35 else Color("ffd47a")
	var side: float = w.slam_exit(core,w.hero)
	var label := "Saia pela direita" if side>0 else "Saia pela esquerda"
	if immobile:
		label = "Imobilizado"
	var pos := Vector2(cx,171)
	var frame := PackedVector2Array([pos+Vector2(-155,0),pos+Vector2(-140,-17),pos+Vector2(140,-17),pos+Vector2(155,0),pos+Vector2(140,17),pos+Vector2(-140,17)])
	draw_colored_polygon(frame,Color("300e21f2"))
	_hex_stroke(frame,accent,1.5)
	_text(cx-115,177,"%s  •  %.1f s" % [label,ceilf(core.warning*10)/10],Color.WHITE,15,230,HORIZONTAL_ALIGNMENT_CENTER,true)
	_bar(cx-126,184,252,3,remaining,accent)
	if not immobile:
		for i in 2:
			var tip := pos+Vector2(side*(128+8*i),0)
			var back := tip-Vector2(side*6,0)
			draw_polyline(PackedVector2Array([back+Vector2.UP*7,tip,back+Vector2.DOWN*7]),accent,2.4,true)

func _statuses(cx: float, base: float) -> void:
	var effects := []
	var hero = w.hero
	if hero.get("stun") != null and hero.stun > 0:
		effects.append(["Atordoado", hero.stun, TEAMS[1]])
	if hero.rooted > 0:
		effects.append(["Imóvel", hero.rooted, TEAMS[1]])
	if hero.get("snare") != null and hero.snare > 0:
		effects.append(["Preso", hero.snare, TEAMS[1]])
	if s.silence > 0:
		effects.append(["Silêncio", s.silence, TEAMS[1]])
	if s.slow_time > 0:
		effects.append(["Lentidão", s.slow_time, TEAMS[1]])
	if s.shield > 0 and s.shield_time > 0:
		effects.append(["Escudo +%d" % s.shield, s.shield_time, UI.CYAN])
	if s.grab_time > 0:
		effects.append(["Arremesso", s.grab_time, UI.GOLD])
	if s.ultimate > 0:
		effects.append([s.hero.ultimate.title, _active_seconds(2), UI.GOLD])
	if s.buff > 0 and s.hero.kit != HeroDefinition.Kit.FRANK:
		effects.append([s.hero.skill_b.title, s.buff, UI.CYAN])
	var count := mini(4, effects.size())
	if count == 0:
		return
	var total_w := count * 150.0 + (count - 1) * 8.0
	var start_x := cx - total_w * 0.5
	var y := base - 34.0 if w.recall <= 0 else base - 82.0
	for i in count:
		var effect: Array = effects[i]
		var x := start_x + i * 158.0
		draw_rect(Rect2(x, y, 150, 26), Color("110d21ea"))
		draw_rect(Rect2(x, y, 3, 26), effect[2])
		if effect[1] <= 1.0:
			draw_rect(Rect2(x+3,y+24,147*effect[1],2),effect[2])
		_text(x + 9, y + 17, effect[0], effect[2], 12, 95)
		_text(x + 102, y + 17, "%.1fs" % effect[1], Color.WHITE, 12, 42, HORIZONTAL_ALIGNMENT_RIGHT)
