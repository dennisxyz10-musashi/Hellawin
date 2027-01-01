extends Control

const UI = preload("res://scripts/interface_style.gd")
const Inventory = preload("res://scripts/systems/inventory.gd")
const COLORS := [Color("69e6ff"),Color("ff879e")]
const TIERS := [3,6,9,15]
var world
var pressed_at := 0
var hover := ""

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 70
	hide()
	visibility_changed.connect(_sync_visibility)

func _sync_visibility() -> void:
	if visible:
		add_to_group("active_build_board")
		queue_redraw()
	elif is_in_group("active_build_board"):
		remove_from_group("active_build_board")

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo or (event.keycode!=KEY_TAB and event.physical_keycode!=KEY_TAB):
		return
	if world.finished or get_tree().paused or world.get_node("Display/BuildMenu").visible:
		return
	if world.has_node("TalentMenu") and world.get_node("TalentMenu").panel.visible:
		return
	if event.pressed:
		pressed_at = Time.get_ticks_msec()
		visible = not visible
	elif Time.get_ticks_msec()-pressed_at>350:
		hide()
	get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		hide()

func _process(_delta: float) -> void:
	if not visible:
		return
	if world.finished or world.get_node("Display/BuildMenu").visible or get_tree().paused:
		hide()
		return
	queue_redraw()

func _label(x: float,y: float,w: float,caption: String,color: Color,px := 15,align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(ThemeDB.fallback_font,Vector2(x,y),caption,align,w,px,color)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("08051ba8"))
	var origin := (size-Vector2(1032,454))*0.5
	draw_set_transform(origin)
	draw_rect(Rect2(0,0,1032,454),Color("100e21fa"))
	draw_rect(Rect2(0,0,1032,454),Color("806690"),false,1)
	_label(23,36,500,"EQUIPAMENTOS E TALENTOS",UI.GOLD,20)
	_label(682,34,324,"AO VIVO     •     "+get_parent()._clock(world.elapsed)+"     •     Tab para fechar",UI.PALE,14,HORIZONTAL_ALIGNMENT_RIGHT)
	var local: int = world.progress.local_team
	var count := [0,0]
	var mouse := get_local_mouse_position()-origin
	hover = ""
	for col in 2:
		var side := (col+local)%2
		var x := 22+col*502
		_label(x,74,480,("SUA EQUIPE" if col==0 else "ADVERSÁRIOS")+"    /    "+("AZUL" if side==0 else "VERMELHA")+"    ·    Nv. "+str(world.progress.level(side)),COLORS[side],15)
		draw_line(Vector2(x,84),Vector2(x+484,84),COLORS[side],2)
	var players: Array = world.players_in_world()
	for i in players.size():
		var p = players[i]
		var side: int = world.progress.teams[p]
		var x := 22+(0 if side==local else 502)
		var y: int = 94+count[side]*96
		count[side] += 1
		var profile = p.get_node("Combat").definition
		var is_me: bool = p==world.hero
		draw_rect(Rect2(x,y,484,88),Color("302238") if is_me else Color("1e1b31"))
		draw_rect(Rect2(x,y,3,88),UI.GOLD if is_me else COLORS[side])
		draw_texture_rect(UI.PORTRAITS[profile.kit],Rect2(x+9,y+12,61,61),false)
		_label(x+78,y+31,108,profile.hero_name,UI.PALE,16)
		_label(x+78,y+57,108,"VOCÊ" if is_me else ("BOT" if world.get("brains")!=null else "J%d"%(i+1)),UI.GOLD if is_me else COLORS[side],12)
		if side==local and not is_me and world.has_method("ally_order"):
			_label(x+78,y+76,108,world.ally_order(i),UI.PALE,12)
		var ids := PackedByteArray()
		var talents: Dictionary
		if world.has_method("build_for"):
			var row: Array = world.build_for(i)
			ids = row[0]
			talents = row[1]
		else:
			for item in world.skills.inventory.slots:
				ids.append(Inventory.CATALOG.find(item))
			talents = world.progress.talents
		for j in 6:
			var box := Rect2(x+188+j*48,y+10,43,43)
			draw_rect(box,Color("0c0b19"))
			draw_rect(box,Color("554664"),false,1)
			if j<ids.size() and ids[j]<Inventory.CATALOG.size():
				var item = Inventory.CATALOG[ids[j]]
				draw_texture_rect(item.icon,box.grow(-1),false)
				if box.has_point(mouse):
					draw_rect(box,UI.GOLD,false,2)
					hover = item.title+"   •   "+item.description
			else:
				_label(box.position.x,y+37,43,"+",Color("574867"),17,HORIZONTAL_ALIGNMENT_CENTER)
		for j in 4:
			var selected: int = talents.get(TIERS[j],-1)
			var label: String = ["Dreno","Proteção","Recarga"][selected] if selected in [0,1,2] else "Nv. "+str(TIERS[j])
			_label(x+188+j*72,y+75,70,label,COLORS[side] if selected>=0 else Color("948ca8"),12)
	if players.size()==1:
		_label(524,146,470,"Modo solo   •   Sem heróis adversários",UI.PALE)
	if hover=="":
		hover = "Passe o mouse sobre um item para ver seu efeito. A partida continua."
	var font := ThemeDB.fallback_font
	draw_multiline_string(font,Vector2(24,418),hover,HORIZONTAL_ALIGNMENT_CENTER,984,14,2,UI.PALE)
