extends Marker2D

@onready var spawn_timer: Timer = %SpawnTimer
@onready var path_follow_2d: PathFollow2D = %PathFollow2D
@onready var main_scene = get_parent().get_parent()

@export var number_of_mobs: int
@export var min_distance_from: float = 1920
@export var max_distance_from: float = 1920
@export var to_spawn: PackedScene

var  off_screen_time: float = 0.0
const OFF_SCREEN_LIMIT: float = 3.0



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_spawn_timer_timeout() -> void:
	
	if main_scene.get_tree().get_nodes_in_group("mob").size() < number_of_mobs:
		#print("spawning")
		var mob = to_spawn.instantiate()
		path_follow_2d.progress += randf_range(50,5000)
		var spawn = path_follow_2d.global_position
		
		mob.position = spawn
		mob.scale = Vector2(5,5)
		

		main_scene.add_child(mob)
	
