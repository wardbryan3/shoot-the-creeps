extends Area2D

@onready var pick_up_sfx: AudioStreamPlayer2D = %PickUpAudioStreamPlayer2D

@export var xp: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		pick_up_sfx.play()
		body.gain_xp(xp)
		visible = false
		await pick_up_sfx.finished
		queue_free()
		
		
