extends RefCounted

const CAPACITY := 6
const CATALOG := [
	preload("res://data/items/hellclaw.tres"),
	preload("res://data/items/bloodfang.tres"),
	preload("res://data/items/overdrive.tres"),
	preload("res://data/items/bonebreaker.tres"),
	preload("res://data/items/hexcore.tres"),
	preload("res://data/items/time_rift.tres"),
	preload("res://data/items/soulpiercer.tres"),
	preload("res://data/items/soul_eater.tres"),
	preload("res://data/items/ironhide.tres"),
	preload("res://data/items/spellguard.tres"),
	preload("res://data/items/titan_heart.tres"),
	preload("res://data/items/unbound.tres"),
	preload("res://data/items/ghoststep.tres"),
	preload("res://data/items/reanimator.tres"),
	preload("res://data/items/last_stand.tres"),
	preload("res://data/items/bounty_hunter.tres"),
	preload("res://data/items/voodoo_circuit.tres"),
	preload("res://data/items/warbeat.tres"),
	preload("res://data/items/soulkeeper.tres"),
	preload("res://data/items/hellbanner.tres"),
	preload("res://data/items/exclusive/black_claws.tres"),
	preload("res://data/items/exclusive/neon_collar.tres"),
	preload("res://data/items/exclusive/pack_fury.tres"),
	preload("res://data/items/exclusive/bloody_fangs.tres"),
	preload("res://data/items/exclusive/wolf_step.tres"),
	preload("res://data/items/exclusive/alpha.tres"),
	preload("res://data/items/exclusive/crimson_spear.tres"),
	preload("res://data/items/exclusive/polymer_wings.tres"),
	preload("res://data/items/exclusive/stable_pact.tres"),
	preload("res://data/items/exclusive/night_swarm.tres"),
	preload("res://data/items/exclusive/vamp_ammo.tres"),
	preload("res://data/items/exclusive/twilight.tres"),
	preload("res://data/items/exclusive/tesla.tres"),
	preload("res://data/items/exclusive/seismic.tres"),
	preload("res://data/items/exclusive/chassis.tres"),
	preload("res://data/items/exclusive/magnet.tres"),
	preload("res://data/items/exclusive/heavy_impact.tres"),
	preload("res://data/items/exclusive/static_charge.tres"),
	preload("res://data/items/exclusive/cyber_cap.tres"),
	preload("res://data/items/exclusive/cutting_wind.tres"),
	preload("res://data/items/exclusive/turbo.tres"),
	preload("res://data/items/exclusive/fast_breath.tres"),
	preload("res://data/items/exclusive/double_gust.tres"),
	preload("res://data/items/exclusive/escape.tres")
]
var active_hero := ""

func active(item: HellItem) -> bool:
	return item.exclusive_to == &"" or item.exclusive_to == active_hero

func secondary(id: StringName) -> float:
	for item in slots:
		if item.id == id and active(item):
			return item.secondary
	return 0.0

var slots: Array[HellItem] = []
var paid := {}
var sales := 0
var regen := 0.0
var last_stand := 0.0

func value(id: StringName) -> float:
	for item in slots:
		if item.id == id and active(item):
			return item.value
	return 0.0

func equip(item: HellItem, owner_name: StringName) -> bool:
	if slots.size() >= CAPACITY or paid.has(item.id) or item.price <= 0:
		return false
	if item.exclusive_to != &"" and item.exclusive_to != owner_name:
		return false
	slots.append(item)
	paid[item.id] = item.price
	return true

func percent() -> int:
	return [50,25,15][mini(sales,2)]

func refund(item: HellItem) -> int:
	return floori(paid.get(item.id,0) * percent() / 100.0)

func sell(item: HellItem) -> int:
	if not slots.has(item):
		return 0
	var amount := refund(item)
	slots.erase(item)
	paid.erase(item.id)
	sales += 1
	return amount
