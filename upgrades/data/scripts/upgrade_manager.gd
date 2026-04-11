extends Node

var all_upgrades: Dictionary = {}         # id -> UpgradeBase
var taken_upgrades: Dictionary = {}       # id -> current_level
var player: Node = null

func _ready() -> void:
	load_all_upgrades()

func load_all_upgrades() -> void:
	var dir = DirAccess.open("res://upgrades/data/")
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres"):
				var upgrade = load("res://upgrades/data/" + file_name)
				all_upgrades[upgrade.id] = upgrade
			file_name = dir.get_next()
		dir.list_dir_end()
	print("Loaded ", all_upgrades.size(), " upgrades")

func get_random_upgrade_options(count: int) -> Array[UpgradeBase]:
	var options: Array[UpgradeBase] = []
	var candidates: Array[UpgradeBase] = []
	
	# Build list of upgrades that are not maxed out
	for id in all_upgrades:
		var upgrade = all_upgrades[id]
		var current_lvl = taken_upgrades.get(id, 0)
		if current_lvl < upgrade.max_level:
			candidates.append(upgrade)
	
	# Weight by rarity (higher rarity = more common)
	candidates.sort_custom(func(a, b): return a.rarity > b.rarity)
	
	# Pick random distinct ones
	candidates.shuffle()
	for i in range(min(count, candidates.size())):
		options.append(candidates[i])
	
	return options

func apply_upgrade(upgrade_id: String) -> void:
	print("Applying upgrade: ", upgrade_id)
	var upgrade = all_upgrades[upgrade_id]
	if not upgrade:
		printerr("Upgrade not found: ", upgrade_id)
		return
	
	# Increase taken level
	var new_level = taken_upgrades.get(upgrade_id, 0) + 1
	taken_upgrades[upgrade_id] = new_level
	
	# Apply the effect
	print("Upgrade found, calling apply")
	upgrade.apply(player)
	
	# Optional: Emit signal for UI update
	upgrade_applied.emit(upgrade_id, new_level)

signal upgrade_applied(upgrade_id: String, new_level: int)
