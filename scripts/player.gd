extends CharacterBody2D

@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_timer: Timer = $AttackTimer
@onready var hp_bar: ProgressBar = %hpBar

var facing_direction: Vector2 = Vector2.DOWN
const COLLISION_RADIUS_DISTANCE: int = 150

@export_category("Debug")
@export var show_attack_cone := true
@export var cone_color := Color(1, 0, 0, 0.3)   # semi-transparent red

@export_category("Stats")
@export var speed: float = 300.0
@export var max_hp_stat: float = 250
@onready var current_hp = max_hp_stat
@export var attack_stat: float = 10
@export var attack_range: float = 200 + COLLISION_RADIUS_DISTANCE
@export var defense_stat: float = 10
@export var range_stat: float = 10



signal dead

func _ready() -> void:
	hp_bar.max_value = max_hp_stat
	hp_bar.modulate = Color.RED
	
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
		velocity.x = x_direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
	
	# Vertical movement / deceleration
	if y_direction != 0:
		velocity.y = y_direction * speed
	else:
		velocity.y = move_toward(velocity.y, 0, speed)
		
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
	if Input.is_action_just_released("attack1"):
		if $AttackTimer.is_stopped():
			attack1()
			$AttackTimer.start()
#endregion
#region hp
	hp_bar.value = current_hp
#endregion
		
func attack1():
	print("Attacking")
	var cone_dot_threshold: float = 0.7 # cos(45deg) ~ 0.707; higher = narrower cone
	
	# Determine current facing direction 
	var current_facing = facing_direction
	
	
	
	var mobs = get_tree().get_nodes_in_group("mob")
	var best_mob = null
	var best_distance = INF
	
	for mob in mobs:
		if not is_instance_valid(mob):
			continue
		var to_mob = mob.global_position - global_position
		var distance = to_mob.length()
		if distance > attack_range:
			continue
		
		# Check if mob is in front (dot product with facing direction)
		var direction_to_mob = to_mob.normalized()
		var dot = current_facing.dot(direction_to_mob)
		if dot >= cone_dot_threshold:
			#in front (consider for closest)
			if distance < best_distance:
				best_distance = distance
				best_mob = mob
	
	if best_mob:
		var actual_distance = global_position.distance_to(best_mob.global_position)
		print("Attacking enemy at distance: ", actual_distance)
		best_mob.take_damage(attack_stat)
	else:
		print("No enemy in front within range")
	
func take_damage(damage):
	var damage_to_take = damage - defense_stat
	if damage_to_take <= 0:
		damage_to_take = 1
	current_hp -= damage_to_take
	print("Player current hp: ", str(current_hp))
	if current_hp <= 0:
		queue_free()
		dead.emit()
		
func _draw():
	if not show_attack_cone:
		return
	

	var effective_range = attack_range - (COLLISION_RADIUS_DISTANCE * 2)
	var cone_dot_threshold := 0.7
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
