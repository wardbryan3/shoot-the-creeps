extends Label

@onready var countdown_timer: Label = $"."
@onready var timer: Timer = $Timer

@export_category("Time")
@export var hours: int
@export var minutes: int
@export var seconds: int

@export_category("Options")
@export var show_zeroes: bool
@export var end_of_game_text: String = "Game Over"

signal countdown_complete

var hours_string: String
var minutes_string: String
var seconds_string: String

var complete_signal_sent: bool = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	timer.start()
	
	set_seconds_string(seconds)
	set_minutes_string(minutes)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	set_seconds_string(seconds)
	set_minutes_string(minutes)
	if hours > 0:
		countdown_timer.text = str(hours) + ":" + minutes_string + ":" + seconds_string
	elif minutes > 0 or show_zeroes:
		countdown_timer.text = minutes_string + ":" + seconds_string
	else:
		countdown_timer.text = seconds_string
		
	if hours == 0 and minutes == 0 and seconds == 0 and !complete_signal_sent:
		print("Time has run out")
		complete_signal_sent = true
		countdown_complete.emit()
		countdown_timer.text = end_of_game_text


func subtract_seconds():
	
	if seconds > 0:
		seconds -= 1
	elif minutes > 0 or hours > 0:
		seconds = 59
		subtract_minutes()

func subtract_minutes():
	print(str(minutes))
	if minutes > 0:
		
		minutes -= 1
	elif hours  > 0:
		
		minutes = 59
		subtract_hours()

func subtract_hours():
	
	if hours > 0:
		print(str)
		hours -= 1
	else:
		hours = 0
	
func set_seconds_string(sec):
	if sec < 10:
		seconds_string = "0" + str(sec)
	else:
		seconds_string = str(sec)

func set_minutes_string(mins):
	if hours > 0 and mins < 10:
		minutes_string = "0" + str(mins)
	elif mins == 0 and !show_zeroes:
		minutes_string = ""
		
	elif mins < 10:
		minutes_string = "0" + str(mins)
	else:
		minutes_string = str(mins)
		
func set_hours_string(hrs):
	hours_string = str(hrs)


func _on_timer_timeout() -> void:
	subtract_seconds()
