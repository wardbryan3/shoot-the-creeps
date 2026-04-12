# upgrades/stat_upgrade.gd
class_name StatUpgrade
extends UpgradeBase

enum StatType { MAX_HEALTH, DAMAGE, SPEED, PICKUP_RANGE, COOLDOWN_REDUCTION }

@export var stat: StatType = StatType.DAMAGE
@export var flat_increase: float = 0.0    # e.g., +10 health
@export var percent_increase: float = 0.0 # e.g., +10% damage (0.1 = 10%)

func apply(player: Node) -> void:
	print("StatUpgrade.apply called for stat: ", stat)
	var stats = player.stats  # Your player's stat holder
	match stat:
		StatType.MAX_HEALTH:
			stats.apply_max_health_bonus(flat_increase, percent_increase)
		StatType.DAMAGE:
			stats.apply_damage_bonus(flat_increase, percent_increase)
		StatType.SPEED:
			stats.apply_speed_bonus(flat_increase, percent_increase)
		StatType.PICKUP_RANGE:
			stats.base_pickup_range += flat_increase
		StatType.COOLDOWN_REDUCTION:
			stats.cooldown_multiplier -= percent_increase  # Lower cooldown is better

func get_current_description(current_level: int) -> String:
	var value = flat_increase if flat_increase != 0 else percent_increase * 100
	var unit = "flat" if flat_increase != 0 else "%"
	return "%s %s %s" % [display_name, value, unit]
