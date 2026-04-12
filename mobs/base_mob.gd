# base_mob.gd
extends CharacterBody2D

class_name BaseMob

@onready var hp_bar: ProgressBar = %hpBar
@onready var animated_sprite_2d: AnimatedSprite2D = %AnimatedSprite2D

@export var stats: StatsComponent

@export_category("Projectile")
@export var projectile_scene: PackedScene


@export_category("XP")
@export var xp_scene: PackedScene
@export var xp_dropped: int

var can_shoot: bool = true
var shoot_timer: float = 0.0

var player: Node2D
var damage_cooldown: float = 0.0
var knockback_remaining: float = 0.0

# Off-screen repositioning
var off_screen_timer: SceneTreeTimer = null
var startup_timer: SceneTreeTimer = null
var has_ever_been_on_screen: bool = false
const OFF_SCREEN_LIMIT: float = 1.0

func _ready():
	# Play default animation
	animated_sprite_2d.play("default")
	# Make sure each mob has it's own stats 
	stats = stats.duplicate(true)
	
	player = get_tree().get_first_node_in_group("player")
	# Setup stats component connections
	if stats:
		stats.health_changed.connect(_on_health_changed)
		stats.death.connect(_on_death)
		hp_bar.max_value = stats.max_health
		hp_bar.value = stats.current_health
	
	# Visibility notifier (must be a child node)
	$VisibleOnScreenNotifier2D.screen_entered.connect(_on_screen_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(_on_screen_exited)
	
	# Startup timer for mobs that spawn off-screen
	startup_timer = get_tree().create_timer(OFF_SCREEN_LIMIT)
	startup_timer.timeout.connect(_on_startup_timeout)

func _physics_process(delta):
	damage_cooldown -= delta
	shoot_timer -= delta
	
	if knockback_remaining > 0:
		print("knockback")
		knockback_remaining -= delta
		move_and_collide(velocity * delta)
		return
	
	if shoot_timer <= 0:
		can_shoot = true
	
	
	if not player:
		return
	
	var direction = (player.global_position - global_position).normalized()
	velocity = direction * stats.get_speed()
	var collision = move_and_collide(velocity * delta)
	if collision:
		if collision.get_collider().name == "Player":
			collide_damage(collision.get_collider())
			# Bounce back immediately
			velocity = velocity.bounce(collision.get_normal()) * 2
			knockback_remaining = 0.1
			# Optionally add a short cooldown before next movement
			await get_tree().create_timer(0.1).timeout
				
	if can_shoot and projectile_scene:
		var dist_to_player = global_position.distance_to(player.global_position)
		if dist_to_player <= stats.base_attack_range:
			shoot_at_player()

func collide_damage(target):
	if damage_cooldown <= 0:
		var damage = stats.get_attack_damage()
		target.take_damage(damage)
		
		damage_cooldown = stats.get_attack_cooldown()

func shoot_at_player():
	if not player or not projectile_scene:
		return
	
	var projectile = projectile_scene.instantiate()
	projectile.global_position = global_position
	projectile.direction = (player.global_position - global_position).normalized()
	projectile.damage = stats.get_attack_damage()
	
	get_parent().add_child(projectile)
	
	can_shoot = false
	shoot_timer = stats.get_attack_cooldown()

func take_damage(amount: float):
	if stats:
		stats.take_damage(amount)

func _on_health_changed(new_health: float):
	hp_bar.value = new_health

func _on_death():
	# Drop XP
	if xp_scene:
		var xp_drop = xp_scene.instantiate()
		xp_drop.global_position = global_position
		xp_drop.xp = xp_dropped
		xp_drop.modulate = Color(xp_dropped/100,1,0)
		get_parent().add_child(xp_drop)
	queue_free()

# --- Visibility handling ---
func _on_screen_entered():
	has_ever_been_on_screen = true
	if startup_timer and startup_timer.time_left > 0:
		startup_timer.timeout.disconnect(_on_startup_timeout)
		startup_timer = null

func _on_screen_exited():
	if has_ever_been_on_screen:
		off_screen_timer = get_tree().create_timer(OFF_SCREEN_LIMIT)
		off_screen_timer.timeout.connect(_reposition_if_still_off_screen)

func _on_startup_timeout():
	if not is_instance_valid(self):
		return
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
		var angle = randf_range(0, TAU)
		var distance = 1100
		global_position = player.global_position + Vector2(cos(angle), sin(angle)) * distance
		velocity = Vector2.ZERO
		
		has_ever_been_on_screen = false
		if startup_timer and startup_timer.time_left > 0:
			startup_timer.timeout.disconnect(_on_startup_timeout)
			startup_timer = null
		if off_screen_timer and off_screen_timer.time_left > 0:
			off_screen_timer.timeout.disconnect(_reposition_if_still_off_screen)
			off_screen_timer = null
		
		startup_timer = get_tree().create_timer(OFF_SCREEN_LIMIT)
		startup_timer.timeout.connect(_on_startup_timeout)
