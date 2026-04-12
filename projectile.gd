extends Area2D

@export var speed: float = 400.0
@export var max_range: float = 600.0
@export var damage: float = 10.0

var start_position: Vector2
var direction: Vector2 = Vector2.RIGHT


func _ready() -> void:
	start_position = global_position
	body_entered.connect(_on_body_entered)



func _process(delta: float) -> void:
	
	global_position += direction * speed * (delta * 2)
	if global_position.distance_to(start_position) >= max_range:
		queue_free()
		

func _on_body_entered(player: Node2D):
	# Check if the node is player
	if player.is_in_group("player"):
		player.take_damage(damage)
		queue_free()
