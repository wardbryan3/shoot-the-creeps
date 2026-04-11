extends Node

@onready var player: CharacterBody2D = %Player
@onready var gui: CanvasLayer = %Main_Gui      # Your Main_Gui scene root (must have unique name)

var spawner: Node  # Will be assigned in _ready()

func _ready():
	# Get spawner reference (child of player)
	spawner = player.get_node("Spawner")
	

	
	# Connect GUI signals
	gui.upgrade_selected.connect(_on_upgrade_selected)
	gui.countdown_complete.connect(_on_game_over)
	
	# Pass player reference to GUI for health/XP bars
	gui.setup_player(player)
	
	# Start difficulty scaling (optional timer)
	_start_difficulty_scaling()
	
	Upgrade_Manager.player = player

func _start_difficulty_scaling():
	var difficulty_timer = Timer.new()
	difficulty_timer.wait_time = 30.0
	difficulty_timer.autostart = true
	difficulty_timer.timeout.connect(_on_difficulty_timeout)
	add_child(difficulty_timer)

func _on_difficulty_timeout():
	if spawner:
		# Increase max mobs, cap at 20
		spawner.number_of_mobs = min(spawner.number_of_mobs + 1, 20)
		# Reduce spawn interval, min 0.5 seconds
		spawner.spawn_timer.wait_time = max(0.5, spawner.spawn_timer.wait_time - 0.05)

func _on_player_leveled_up():
	get_tree().paused = true
	var options = Upgrade_Manager.get_random_upgrade_options(3)
	gui.show_upgrade_options(options)

func _on_upgrade_selected(index: int):
	var chosen = gui.upgrade_options[index]
	Upgrade_Manager.apply_upgrade(chosen.id)
	gui.hide_upgrade_ui()
	get_tree().paused = false

func _on_game_over():
	print("Game Over – time ran out")
	get_tree().paused = true
	# You can add a game over screen or reload scene here
