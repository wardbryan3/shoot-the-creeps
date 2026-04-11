# upgrades/upgrade_base.gd
class_name UpgradeBase
extends Resource

@export var id: String = ""               # Unique identifier, e.g. "health_boost"
@export var display_name: String = ""     # "Toughness"
@export var description: String = ""      # "Increase maximum health by 10"
@export var icon: Texture2D = null
@export var max_level: int = 1            # 1 = one-time, >1 = stackable
@export var rarity: float = 1.0           # Weight for random selection (higher = more common)

# Called when the player picks this upgrade
func apply(player: Node) -> void:
	# Override in child classes
	pass

# Called when we need to show current level effect (for UI)
func get_current_description(current_level: int) -> String:
	return description
