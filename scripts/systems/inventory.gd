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
	preload("res://data/items/hellbanner.tres")
]
var slots: Array[HellItem] = []
var paid := {}
var sales := 0
var regen := 0.0
var last_stand := 0.0

func value(id: StringName) -> float:
	for item in slots:
		if item.id == id:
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
