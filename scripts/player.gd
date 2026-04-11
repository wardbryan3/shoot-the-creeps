extends CharacterBody2D

@onready var attack_audio: AudioStreamPlayer2D = %AttackAudio
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_timer: Timer = $AttackTimer
@onready var needed_xp: int = 10
@onready var current_xp: int = 0
@onready var stats: StatsComponent = $StatsComponent
@onready var attack_animation: AnimatedSprite2D = %AttackAnimation

@onready var current_level: int = 1

@export_category("Debug")
@export var show_attack_cone := true
@export var cone_color := Color(1, 0, 0, 0.3)   # semi-transparent red


const COLLISION_RADIUS_DISTANCE: int = 150
var facing_direction: Vector2 = Vector2.UP



signal dead
signal leveled_up
signal xp_changed(current_xp, needed_xp)


func _ready() -> void:

	
	current_xp = 0
	
	attack_animation.animation_finished.connect(_on_attack_animation_finished)
	attack_animation.visible = false
	
	stats.death.connect(_on_player_death)
	
	if show_attack_cone:
		set_process(true)
	
func _physics_process(delta: float) -> void:
	#region debug
	if show_attack_cone:
		queue_redraw()
	#endregion
	#region Movement
	var x_direction := Input.get_axis("walk_left", "walk_right")
	var y_direction := Input.get_axis("walk_up", "walk_down")
	
	
	
	# Horizontal movement / deceleration
	if x_direction != 0:
		velocity.x = x_direction * stats.get_speed()
	else:
		velocity.x = move_toward(velocity.x, 0, stats.get_speed())
	
	# Vertical movement / deceleration
	if y_direction != 0:
		velocity.y = y_direction * stats.get_speed()
	else:
		velocity.y = move_toward(velocity.y, 0, stats.get_speed())
		
	# Facing direction detection
	var input_direction = Vector2(x_direction,y_direction)
	if input_direction != Vector2.ZERO:
		facing_direction = input_direction.normalized()
		
	# Animation handling
	if x_direction != 0:
		# Horizontal movement
		animated_sprite_2d.flip_h = velocity.x > 0   # >0 = right, adjust if sprite faces right by default
		animated_sprite_2d.play("walk_sideways")
	elif y_direction != 0:
		# Vertical movement
		if velocity.y > 0:
			animated_sprite_2d.play("walk_down")
		else:
			animated_sprite_2d.play("walk_up")
	else:
		# Idle – no movement
		animated_sprite_2d.stop()
	
	move_and_slide()
#endregion
#region Attacking
	if Input.is_action_pressed("attack1"):
		if $AttackTimer.is_stopped():
			attack1()
			$AttackTimer.start()
#endregion
#region checks/ updates
	attract_pickups(delta)
	if current_xp >= needed_xp:
		level_up()
#endregion
		
func attack1():
	#print("Attacking")
	attack_audio.play()
	
	# --- Attack animation (sprite faces down by default) ---
	var attack_offset = 32
	
	var attack_pos = facing_direction * attack_offset
	attack_animation.position = attack_pos
	# Adjust rotation because sprite faces down (south) by default
	attack_animation.rotation = facing_direction.angle() - (PI / 2.0)
	attack_animation.visible = true
	attack_animation.play("default")  # or your animation name
	
	
	var cone_dot_threshold: float = 0.8 # cos(45deg) ~ 0.707; higher = narrower cone
	
	# Determine current facing direction 
	var current_facing = facing_direction
	
	
	
	var mobs = get_tree().get_nodes_in_group("mob")
	var best_distance = INF
	
	for mob in mobs:
		if not is_instance_valid(mob):
			continue
		var to_mob = mob.global_position - global_position
		var distance = to_mob.length()
		if distance > stats.get_attack_range():
			continue
		
		# Check if mob is in front (dot product with facing direction)
		var direction_to_mob = to_mob.normalized()
		var dot = current_facing.dot(direction_to_mob)
		if dot >= cone_dot_threshold:
			# In Front take damage
			if distance < best_distance:
				best_distance = distance
				mob.take_damage(stats.get_attack_damage())
	
func attract_pickups(delta):
	
	var pickups = get_tree().get_nodes_in_group("pickups")
	var distance_and_speed = stats.get_pickup_range()
	for pickup in pickups:
		print("pickup in range")
		if pickup.global_position.distance_to(global_position) <= distance_and_speed:
			var direction = (global_position - pickup.global_position).normalized()
			pickup.global_position += direction * distance_and_speed * delta


func _on_attack_animation_finished():
	attack_animation.visible = false

func take_damage(damage):
	stats.take_damage(damage)
	
func level_up():
	current_xp = current_xp - needed_xp
	var last_needed_xp = needed_xp
	needed_xp = last_needed_xp * 1.5
	xp_changed.emit(current_xp, needed_xp)
	#print("gained level")
	leveled_up.emit()

func gain_xp(xp):
	current_xp += xp
	xp_changed.emit(current_xp, needed_xp)
	#print("gained xp: " + str(current_xp))
	
func _on_player_death():
	queue_free()
	dead.emit()
	
func _draw():
	if not show_attack_cone:
		return
	

	var effective_range = stats.get_attack_range() - (COLLISION_RADIUS_DISTANCE * 2)
	var cone_dot_threshold := 0.8
	var half_angle_rad := acos(cone_dot_threshold)
	
	# Get facing direction
	var current_facing = facing_direction
	var input_dir = Vector2(Input.get_axis("walk_left", "walk_right"),
							Input.get_axis("walk_up", "walk_down"))
	if input_dir != Vector2.ZERO:
		current_facing = input_dir.normalized()
	
	var facing_angle = current_facing.angle()
	var start_angle = facing_angle - half_angle_rad
	var end_angle = facing_angle + half_angle_rad
	
	# Build polygon points for filled sector
	var points = PackedVector2Array()
	points.append(Vector2.ZERO)  # center of cone
	
	# Number of segments on the arc (higher = smoother)
	var segments = 32
	for i in range(segments + 1):
		var t = float(i) / segments
		var angle = start_angle + t * (end_angle - start_angle)
		var point = Vector2(cos(angle), sin(angle)) * effective_range
		points.append(point)
	
	# Draw filled cone
	draw_polygon(points, PackedColorArray([cone_color]))
	
	# Optional: draw outline of the cone (looks nicer)
	var outline_color = Color(1, 0, 0, 0.8)
	for i in range(1, points.size() - 1):
		draw_line(points[i], points[i+1], outline_color, 1.0)
	draw_line(points[0], points[1], outline_color, 1.0)      # left edge
	draw_line(points[0], points[points.size()-1], outline_color, 1.0)  # right edge
	
	# Draw center line
	var line_end = current_facing * effective_range
	draw_line(Vector2.ZERO, line_end, Color(1, 1, 0, 0.8), 2.0)
