extends CanvasLayer

# UI Elements (must have unique names in the scene)
@onready var button: Button = %Button
@onready var button_2: Button = %Button2
@onready var button_3: Button = %Button3
@onready var description_label: Label = %AbilitiyDescriptionLabel
@onready var health_bar: TextureProgressBar = %HealthProgressBar
@onready var exp_bar: TextureProgressBar = %ExpProgressBar
@onready var countdown_timer: Label = %CountdownTimer   # Your countdown timer node (if it's a Label)

# Internal state
var upgrade_options: Array[UpgradeBase]
var player_ref: CharacterBody2D = null

# Signals
signal upgrade_selected(index: int)
signal countdown_complete   # forwarded from the countdown timer

func _ready():
	# Connect button signals
	button.pressed.connect(_on_button_pressed.bind(0))
	button_2.pressed.connect(_on_button_pressed.bind(1))
	button_3.pressed.connect(_on_button_pressed.bind(2))
	
	button.focus_entered.connect(_on_focused.bind(0))
	button_2.focus_entered.connect(_on_focused.bind(1))
	button_3.focus_entered.connect(_on_focused.bind(2))
	
	# Hide upgrade UI initially
	hide_upgrade_ui()
	
	# Forward countdown timer's signal (if it has one)
	if countdown_timer.has_signal("countdown_complete"):
		countdown_timer.countdown_complete.connect(_on_countdown_finished)

func setup_player(player: CharacterBody2D):
	player_ref = player
	var stats = player.stats
	stats.health_changed.connect(_update_health_bar)
	player.xp_changed.connect(_update_xp_bar)
	# Initial updates
	_update_health_bar(stats.current_health)
	_update_xp_bar(player.current_xp, player.needed_xp)

func show_upgrade_options(options: Array[UpgradeBase]):
	upgrade_options = options
	button.text = options[0].display_name
	button_2.text = options[1].display_name
	button_3.text = options[2].display_name
	
	button.visible = true
	button_2.visible = true
	button_3.visible = true
	description_label.visible = true
	
	button_2.grab_focus()
	_on_focused(1)   # update description for initial focus

func hide_upgrade_ui():
	button.visible = false
	button_2.visible = false
	button_3.visible = false
	description_label.visible = false
	upgrade_options = []

func _on_button_pressed(index: int):
	upgrade_selected.emit(index)

func _on_focused(index: int):
	if upgrade_options and index < upgrade_options.size():
		description_label.text = upgrade_options[index].description
	else:
		description_label.text = ""

func _update_health_bar(new_health: float):
	if not player_ref:
		print("no player ref")
		return
	var stats = player_ref.stats
	health_bar.max_value = stats.max_health
	health_bar.value = new_health

func _update_xp_bar(current: int, needed: int):
	exp_bar.max_value = needed
	exp_bar.value = current

func _on_countdown_finished():
	countdown_complete.emit()
