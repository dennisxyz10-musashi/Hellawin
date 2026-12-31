class_name InputBindings
extends RefCounted

const CONFIG_PATH := "user://controls.cfg"
const REBINDABLE := [
	"move_left", "move_right", "jump", "move_down",
	"attack", "skill_a", "skill_b", "ultimate",
	"build_menu", "overview", "next_hero",
]

static func rebind_key(action: String, physical_keycode: Key) -> bool:
	if not InputMap.has_action(action) or physical_keycode == KEY_NONE:
		return false
	for ev in InputMap.action_get_events(action).duplicate():
		if ev is InputEventKey:
			InputMap.action_erase_event(action, ev)
	var key_ev := InputEventKey.new()
	key_ev.physical_keycode = physical_keycode
	InputMap.action_add_event(action, key_ev)
	return true

static func get_primary_key(action: String) -> Key:
	if not InputMap.has_action(action):
		return KEY_NONE
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			return ev.physical_keycode if ev.physical_keycode != KEY_NONE else ev.keycode
	return KEY_NONE

static func save_bindings(path := CONFIG_PATH) -> bool:
	var cfg := ConfigFile.new()
	for action in REBINDABLE:
		var code := get_primary_key(action)
		if code != KEY_NONE:
			cfg.set_value("keys", action, int(code))
	return cfg.save(path) == OK

static func load_bindings(path := CONFIG_PATH) -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return false
	for action in REBINDABLE:
		if cfg.has_section_key("keys", action):
			var code := int(cfg.get_value("keys", action, 0))
			if code > 0:
				rebind_key(action, code as Key)
	return true
