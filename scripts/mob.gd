extends CharacterBody2D

@onready var hp_bar: ProgressBar = %hpBar


@export_category("Stats")
@export var speed: float = 120.0
@export var max_hp_stat: float = 10
@onready var current_hp:float = max_hp_stat
@export var attack_stat: float = 1
@export var defense_stat: float = 1


var player: Node2D
var damage_cooldown: float = 0.0



func _ready():
	player = get_tree().get_first_node_in_group("player")
	hp_bar.max_value = max_hp_stat
	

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
				collide_damage(collision.get_collider() ,attack_stat)
	
	hp_bar.value = current_hp



func take_damage(damage):
	current_hp = current_hp - (damage - defense_stat )
	if current_hp <= 0:
		queue_free()

func collide_damage(target, attack_stat):
	print("Dealing damage to: " + target.name)
	target.take_damage(attack_stat)
