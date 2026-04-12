extends Resource
class_name StatsComponent

## Base stats (can be modified by upgrades)
@export var max_health: float = 100.0
var current_health: float
@export var base_speed: float = 300.0
@export var base_attack: float = 10.0
@export var base_defense: float = 10.0
@export var base_attack_speed: float = 1.0
@export var base_attack_range: float = 350.0  # COLLISION_RADIUS_DISTANCE + range
@export var base_pickup_range: float = 105.0   # for XP orbs

## Multipliers (applied on top of base stats)
@export var damage_multiplier: float = 1.0    # 1.0 = 100% damage
@export var speed_multiplier: float = 1.0
@export var defense_multiplier: float = 1.0
@export var cooldown_multiplier: float = 1.0  # lower = faster attacks

func _init() -> void:
	current_health = max_health
	
## Final computed stats (used by player)
func get_speed() -> float:
	return base_speed * speed_multiplier

func get_attack_damage() -> float:
	return base_attack * damage_multiplier

func get_defense() -> float:
	return base_defense * defense_multiplier

func get_attack_range() -> float:
	return base_attack_range

func get_attack_cooldown() -> float:
	return (1.0 / base_attack_speed) * cooldown_multiplier

func get_pickup_range() -> float:
	return base_pickup_range

## Modifier methods (called by upgrades)
func apply_damage_bonus(flat: float, percent: float = 0.0) -> void:
	base_attack += flat
	if percent != 0.0:
		damage_multiplier += percent


func apply_speed_bonus(flat: float, percent: float = 0.0) -> void:
	base_speed += flat
	if percent != 0.0:
		speed_multiplier += percent

func apply_max_health_bonus(flat: float, percent: float = 0.0) -> void:
	max_health += flat
	if percent != 0.0:
		max_health *= (1.0 + percent)
	# Also heal by the same amount (full heal is optional)
	current_health = max_health
	health_changed.emit(current_health)

func apply_cooldown_reduction(percent: float) -> void:
	cooldown_multiplier -= percent  # e.g., -0.1 = 10% faster cooldown

func take_damage(amount: float) -> void:
	var defense = get_defense()
	var damage_taken = max(1.0, amount - defense)
	current_health -= damage_taken
	health_changed.emit(current_health)
	if current_health <= 0:
		current_health = 0
		# Emit a signal for death (the player script will handle game over)
		death.emit()

func heal(amount: float) -> void:
	current_health = min(max_health, current_health + amount)
	health_changed.emit(current_health)

signal death
signal health_changed(new_health)
