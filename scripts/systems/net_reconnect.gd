class_name NetReconnect
extends RefCounted

var saved_states := {} # token -> Dictionary

func save_player(token: String, actor: Node2D, progress = null) -> Dictionary:
	if token.is_empty() or not is_instance_valid(actor):
		return {}
	var combat = actor.get_node_or_null("Combat")
	var skills = combat.get_node_or_null("Skills") if combat else null
	var state := {
		"pos": actor.position,
		"hero_index": combat.index if combat else 0,
		"hp": skills.hp if skills else 0,
		"gold": progress.wallets.get(actor, 0) if progress else 0,
		"items": [],
		"talents": progress.talents.duplicate() if progress else {},
	}
	if skills and skills.inventory:
		for item in skills.inventory.slots:
			state.items.append(item.id)
	saved_states[token] = state
	return state

func has_state(token: String) -> bool:
	return saved_states.has(token)

func restore_player(token: String, actor: Node2D, progress = null) -> bool:
	if not saved_states.has(token) or not is_instance_valid(actor):
		return false
	var state: Dictionary = saved_states[token]
	actor.position = state.pos
	var combat = actor.get_node_or_null("Combat")
	if combat:
		combat._select(int(state.hero_index))
		var skills = combat.get_node_or_null("Skills")
		if skills:
			skills.hp = clampi(int(state.hp), 1, skills.maximum)
			if skills.inventory:
				skills.inventory.slots.clear()
				skills.inventory.paid.clear()
				for item_id in state.items:
					for catalog_item in skills.inventory.CATALOG:
						if catalog_item.id == item_id:
							skills.inventory.equip(catalog_item, combat.definition.hero_name)
							break
	if progress:
		progress.wallets[actor] = int(state.gold)
		progress.talents = state.talents.duplicate()
	saved_states.erase(token)
	return true
