extends CharacterBody2D

@onready var hp_bar: ProgressBar = %hpBar

@export_category("Stats")
@export var speed: float = 120.0
@export var max_hp_stat: float = 10
@onready var current_hp: float = max_hp_stat
@export var attack_stat: float = 1
@export var defense_stat: float = 1

@export_category("XP")
@export var xpScene: PackedScene

var player: Node2D
var damage_cooldown: float = 0.0

# Off-screen repositioning
var off_screen_timer: SceneTreeTimer = null
var startup_timer: SceneTreeTimer = null
var has_ever_been_on_screen: bool = false
const OFF_SCREEN_LIMIT: float = 3.0

func _ready():
	player = get_tree().get_first_node_in_group("player")
	hp_bar.max_value = max_hp_stat
	
	# Setup visibility notifier
	$VisibleOnScreenNotifier2D.screen_entered.connect(_on_screen_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(_on_screen_exited)
	
	# Startup timer for mobs that spawn off-screen
	startup_timer = get_tree().create_timer(OFF_SCREEN_LIMIT)
	startup_timer.timeout.connect(_on_startup_timeout)

func _physics_process(delta):
	damage_cooldown -= delta
	
	if not player:
		return
	var direction = (player.global_position - global_position).normalized()
	velocity = direction * speed
	if move_and_slide():
		for i in get_slide_collision_count():
			var collision = get_slide_collision(i)
			if collision.get_collider().name == "Player":
				collide_damage(collision.get_collider(), attack_stat)
	
	hp_bar.value = current_hp

func take_damage(damage: float):
	current_hp -= (damage - defense_stat)
	if current_hp <= 0:
		var xp_drop = xpScene.instantiate()
		xp_drop.global_position = global_position
		get_parent().add_child(xp_drop)
		queue_free()

func collide_damage(target, attack_stat):
	print("Dealing damage to: " + target.name)
	target.take_damage(attack_stat)

# --- Visibility handling ---
func _on_screen_entered():
	has_ever_been_on_screen = true
	
	# Cancel startup timer if still running
	if startup_timer and startup_timer.time_left > 0:
		startup_timer.timeout.disconnect(_on_startup_timeout)
		startup_timer = null

func _on_screen_exited():
	# Only start off-screen timer if the mob has ever been on screen
	if has_ever_been_on_screen:
		off_screen_timer = get_tree().create_timer(OFF_SCREEN_LIMIT)
		off_screen_timer.timeout.connect(_reposition_if_still_off_screen)

func _on_startup_timeout():
	if not is_instance_valid(self):
		return
	# Reposition only if still off-screen
	if not $VisibleOnScreenNotifier2D.is_on_screen():
		reposition()
	startup_timer = null

func _reposition_if_still_off_screen():
	if not is_instance_valid(self):
		return
	if not $VisibleOnScreenNotifier2D.is_on_screen():
		reposition()
	off_screen_timer = null

func reposition():
	if not player:
		player = get_tree().get_first_node_in_group("player")
	if player:
		# Place the mob in a circle around the player
		var angle = randf_range(0, TAU)
		var distance = 1100
		global_position = player.global_position + Vector2(cos(angle), sin(angle)) * distance
		velocity = Vector2.ZERO  # reset velocity to avoid sliding
		
		# Reset flags and cancel any pending timers
		has_ever_been_on_screen = false
		
		if startup_timer and startup_timer.time_left > 0:
			startup_timer.timeout.disconnect(_on_startup_timeout)
			startup_timer = null
		
		if off_screen_timer and off_screen_timer.time_left > 0:
			off_screen_timer.timeout.disconnect(_reposition_if_still_off_screen)
			off_screen_timer = null
		
		# Start a new startup timer for the repositioned mob
		startup_timer = get_tree().create_timer(OFF_SCREEN_LIMIT)
		startup_timer.timeout.connect(_on_startup_timeout)
