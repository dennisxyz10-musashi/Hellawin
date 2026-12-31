extends Control

const ART = preload("res://assets/art/hellshop.jpg")
const COLORS = [Color("ff606d"),Color("bf82ff"),Color("67aaff"),Color("44e2cb"),Color("ffbd4e")]
const TYPES = ["DANO FÍSICO","DANO MÁGICO","DEFESA","UTILIDADE","SUPORTE"]
const GOLD = Color("ffca64")
@onready var world = get_parent().get_parent()
@onready var progress = world.get_node("Progression")
@onready var bag = world.get_node("Hero/Combat/Skills").inventory
var purchases: Array[Button] = []
var slots: Array[Button] = []
var choices: Array[Button] = []
var selection := 0
var funds: Label
var hero_title: Label
var item_name: Label
var details: Label
var category: Label
var state: Label
var resale: Label
var preview: TextureRect
var buy_button: Button
var sell_button: Button
var talent_title: Label
var confirm := ConfirmationDialog.new()
var pending: HellItem

func _label(x: int,y: int,w: int,h: int,font_size := 16,tint := Color.WHITE) -> Label:
	var label := Label.new()
	label.position = Vector2(x,y)
	label.size = Vector2(w,h)
	label.add_theme_font_size_override("font_size",font_size)
	label.modulate = tint
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label

func _button(x: int,y: int,w: int,h: int,title: String) -> Button:
	var button := Button.new()
	button.position = Vector2(x,y)
	button.size = Vector2(w,h)
	button.text = title
	button.add_theme_font_size_override("font_size",15)
	add_child(button)
	return button

func _tile(x: int,y: int,d: int) -> Button:
	var button := _button(x,y,d,d,"")
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width",d-11)
	return button

func _style(button: Button, tint: Color, selected: bool) -> void:
	var style := StyleBoxFlat.new()
	if purchases.find(button) in range(20):
		style.content_margin_bottom = 21
		style.content_margin_top = 4
	style.bg_color = Color("191b27")
	style.border_color = GOLD if selected else tint.darkened(0.25)
	style.set_border_width_all(3 if selected else 1)
	style.set_corner_radius_all(7)
	button.add_theme_stylebox_override("normal",style)
	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = Color("34364a")
	button.add_theme_stylebox_override("hover",hover)
	button.add_theme_stylebox_override("disabled",style)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	_label(215,28,322,43,29,GOLD).text = "HELLSHOP"
	funds = _label(646,27,222,44,23,GOLD)
	_button(905,30,126,38,"Fechar  [F]").pressed.connect(_close)
	hero_title = _label(32,138,142,52,15,GOLD)
	_label(28,562,146,32,12,Color("c5b6cf")).text = "Experimentais"
	for i in 20:
		var item: HellItem = bag.CATALOG[i]
		var x := 241 + (i%4)*101
		var y := 90 + (i/4)*86
		var button := _tile(x,y,79)
		button.icon = item.icon
		button.tooltip_text = tr(item.title) + "  •  " + tr(item.description)
		button.focus_entered.connect(_select.bind(i))
		button.pressed.connect(_select.bind(i))
		purchases.append(button)
		var price := _label(x+4,y+57,71,18,13,GOLD)
		price.name = "Price%d" % i
		var dark := StyleBoxFlat.new()
		dark.bg_color = Color("191b27")
		price.add_theme_stylebox_override("normal",dark)
	for i in range(20,bag.CATALOG.size()):
		var item: HellItem = bag.CATALOG[i]
		var button := _button(34,200+((i-20)%6)*60,138,54,"")
		button.icon = item.icon
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width",38)
		button.add_theme_font_size_override("font_size",13)
		button.tooltip_text = item.title+" • "+item.description
		button.focus_entered.connect(_select.bind(i))
		button.pressed.connect(_select.bind(i))
		purchases.append(button)
	_label(194,518,460,22,14,GOLD).text = "INVENTÁRIO     /     6 ESPAÇOS"
	for i in 6:
		var button := _tile(222+i*69,543,55)
		button.pressed.connect(_slot.bind(i))
		button.focus_entered.connect(_slot.bind(i))
		slots.append(button)
	category = _label(752,92,275,25,14)
	item_name = _label(752,116,275,40,20)
	preview = TextureRect.new()
	preview.position = Vector2(657,88)
	preview.size = Vector2(80,80)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(preview)
	details = _label(653,175,382,68,16)
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	state = _label(644,244,405,26,15,GOLD)
	buy_button = _button(659,281,173,43,"Comprar")
	buy_button.pressed.connect(_buy)
	sell_button = _button(848,281,173,43,"Vender")
	sell_button.pressed.connect(_request_sale)
	resale = _label(643,334,402,28,14)
	talent_title = _label(647,383,396,50,16,GOLD)
	for i in 3:
		var button := _button(656,439+i*50,374,41,"")
		button.pressed.connect(_choose.bind(i))
		choices.append(button)
	confirm.title = "Confirmar revenda"
	confirm.ok_button_text = "Confirmar venda"
	confirm.cancel_button_text = "Cancelar"
	confirm.confirmed.connect(_sell)
	confirm.canceled.connect(_cancel_sale)
	confirm.window_input.connect(func(event: InputEvent):
		if event.is_action_pressed("ui_cancel"):
			confirm.set_input_as_handled()
			_cancel_sale())
	add_child(confirm)

func _draw() -> void:
	draw_rect(Rect2(-1500,-900,4100,2600),Color("060512cb"))
	draw_rect(Rect2(0,0,1072,620),Color("101019"))
	draw_texture_rect_region(ART,Rect2(0,0,1072,620),Rect2(0,0,896,1200))
	draw_rect(Rect2(26,25,1020,570),Color("101019"))
	draw_rect(Rect2(22,29,1028,575),Color("101019"))
	draw_texture_rect_region(ART,Rect2(26,25,1016,51),Rect2(29,62,254,62))
	draw_texture_rect_region(ART,Rect2(26,12,154,119),Rect2(308,0,280,216))
	for x in [188,630]:
		draw_texture_rect_region(ART,Rect2(x,85,12,512),Rect2(159,191,14,740))
	draw_line(Vector2(651,375),Vector2(1030,375),Color("74583d"),2)
	draw_line(Vector2(210,515),Vector2(620,515),Color("74583d"),2)

func _input(event: InputEvent) -> void:
	if confirm.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_cancel_sale()
		return
	if world.finished or confirm.visible:
		return
	if event.is_action_pressed("build_menu"):
		if visible:
			_close()
		elif world.at_base() and not get_tree().paused:
			if not world.has_method("trade"):
				get_tree().paused = true
			if not bag.active(bag.CATALOG[selection]):
				selection = 0
			show()
			_refresh()
			_focus_selection()
		get_viewport().set_input_as_handled()
	elif visible and event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()

func _close() -> void:
	hide()
	get_tree().paused = false

func _focus_selection() -> void:
	if purchases[selection].visible:
		purchases[selection].grab_focus()
	elif bag.slots.has(bag.CATALOG[selection]):
		slots[bag.slots.find(bag.CATALOG[selection])].grab_focus()
	else:
		purchases[0].grab_focus()

func _select(index: int) -> void:
	selection = index
	_refresh()

func _slot(index: int) -> void:
	if index < bag.slots.size():
		_select(bag.CATALOG.find(bag.slots[index]))

func _buy() -> void:
	if world.has_method("trade"):
		world.link.order(0,selection,0)
	else:
		progress.buy(world.hero,selection)
	_refresh()
	_focus_selection()

func _request_sale() -> void:
	var item: HellItem = bag.CATALOG[selection]
	if not bag.slots.has(item):
		return
	pending = item
	confirm.dialog_text = "%s\nValor pago: %d Gold\nVendas anteriores: %d\nRevenda: %d%%  •  Retorno: %d Gold" % [
		tr(item.title),bag.paid[item.id],bag.sales,bag.percent(),bag.refund(item)]
	confirm.popup_centered(Vector2i(380,185))

func _cancel_sale() -> void:
	pending = null
	confirm.hide()
	sell_button.grab_focus()

func _sell() -> void:
	if pending and visible:
		if world.has_method("trade"):
			world.link.order(1,bag.CATALOG.find(pending),0)
		else:
			progress.sell(world.hero,pending)
		if not bag.active(pending):
			selection = 0
	pending = null
	_refresh()
	_focus_selection()

func _choose(index: int) -> void:
	if world.has_method("trade"):
		world.link.order(2,index,progress.next_choice())
	else:
		progress.choose(progress.next_choice(),index)
	_refresh()
	_focus_selection()

func _refresh() -> void:
	var gold: int = progress.wallets[world.hero]
	var item: HellItem = bag.CATALOG[selection]
	var owned: bool = bag.slots.has(item)
	funds.text = "%d  GOLD" % gold
	hero_title.text = "EXCLUSIVOS\n" + world.skills.hero.hero_name
	item_name.text = tr(item.title)
	category.text = TYPES[item.category] if selection<20 else "EXCLUSIVO • "+str(item.exclusive_to).to_upper()
	for i in range(20,bag.CATALOG.size()):
		var offer: HellItem = bag.CATALOG[i]
		purchases[i].visible = bag.active(offer)
		purchases[i].text = offer.title.get_slice(" ",0)+"\n"+("✓" if bag.slots.has(offer) else str(offer.price))
		_style(purchases[i],GOLD,selection==i)
	category.modulate = COLORS[item.category]
	preview.texture = item.icon
	details.text = tr(item.description)
	for i in 20:
		var entry: HellItem = bag.CATALOG[i]
		_style(purchases[i],COLORS[entry.category],selection==i)
		get_node("Price%d"%i).text = "✓" if bag.slots.has(entry) else str(entry.price)
	for i in 6:
		var full: bool = i < bag.slots.size()
		slots[i].icon = bag.slots[i].icon if full else null
		slots[i].disabled = not full
		slots[i].modulate = Color.WHITE if not full or bag.active(bag.slots[i]) else Color("827e91")
		slots[i].text = "" if full else "+"
		_style(slots[i],Color("716680"),full and bag.slots[i]==item)
	buy_button.disabled = not bag.active(item) or owned or gold < item.price or bag.slots.size() >= 6
	sell_button.disabled = not owned
	state.text = "%d Gold" % item.price
	if owned:
		state.text = ("Equipado" if bag.active(item) else "Inativo") + "   •   Revenda por %d Gold" % bag.refund(item)
	elif bag.slots.size() >= 6:
		state.text += "   •   Inventário cheio"
	elif gold < item.price:
		state.text += "   •   Ouro insuficiente"
	resale.text = "Revenda atual %d%%    /    50%% → 25%% → 15%%" % bag.percent()
	var tier: int = progress.next_choice()
	talent_title.text = "Talento do nível %d" % tier if tier else "Talentos   •   %d / 4   •   Níveis 3, 6, 9 e 15" % progress.talents.size()
	var bonus: float = progress.rules.ascension_bonus if tier == 15 else progress.rules.talent_bonus
	for i in 3:
		choices[i].disabled = tier == 0
		choices[i].text = "%s    +%d%%" % [progress.TALENTS[i],roundi(100*(bonus if tier else progress.talent(i)))]
