extends CharacterBody2D

# === MOVEMENT SETTINGS ===
const SPEED = 50.0
const JUMP_HEIGHT = 16.0  # Height untuk naik 1 layer (2 × tile_height)
const ATTACK_DURATION = 0.4

# === STATE ===
var is_attacking = false
var is_jumping = false
var attack_timer = 0.0
var jump_timer = 0.0
var jump_start_y = 0.0
var tile_height = 8  # Untuk isometric 32×16
var base_y = 0
var current_layer = 0
var target_layer = 0  # Layer tujuan saat jump

# === REFERENCES ===
@onready var sprite = $AnimatedSprite2D
@onready var camera = $Camera2D

func _ready():
	sprite.play("idle")
	sprite.speed_scale = 1.5
	add_to_group("player")
	base_y = global_position.y

func _physics_process(delta):
	# Handle attack timer
	if is_attacking:
		attack_timer -= delta
		if attack_timer <= 0:
			is_attacking = false
			sprite.play("idle")
	
	# Handle jump
	if is_jumping:
		handle_jump(delta)
		return
	
	# Handle attacking
	if is_attacking:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	
	# Handle movement
	handle_movement()
	
	# Update animation
	update_animation()
	
	# Move character
	move_and_slide()
	
	# Adjust height
	adjust_height_for_tiles()
	
	# Check water death
	check_water_death()

func handle_movement():
	var direction = Vector2.ZERO
	
	if Input.is_key_pressed(KEY_W):
		direction.y = -1
	if Input.is_key_pressed(KEY_S):
		direction.y = 1
	if Input.is_key_pressed(KEY_A):
		direction.x = -1
	if Input.is_key_pressed(KEY_D):
		direction.x = 1
	
	direction = direction.normalized()
	
	if direction != Vector2.ZERO:
		# Check if trying to move to different layer
		var next_pos = global_position + (direction * SPEED * get_physics_process_delta_time())
		var next_layer = get_layer_at_position(next_pos)
		
		# Kalau beda layer, block movement (kecuali jump)
		if next_layer != current_layer:
			velocity = Vector2.ZERO
			return
		
		velocity = direction * SPEED
		
		if direction.x != 0:
			sprite.flip_h = (direction.x < 0)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, SPEED)

func handle_jump(delta):
	jump_timer += delta
	
	# Smooth jump animation (parabola)
	var progress = jump_timer / 0.3  # Jump duration 0.3 detik
	
	if progress >= 1.0:
		# Jump selesai
		is_jumping = false
		current_layer = target_layer
		global_position.y = base_y - (current_layer * tile_height)
		sprite.play("idle")
	else:
		# Animasi jump (naik lalu turun)
		var jump_curve = sin(progress * PI)  # Parabola
		var jump_offset = jump_curve * JUMP_HEIGHT
		global_position.y = jump_start_y - jump_offset

func adjust_height_for_tiles():
	if is_jumping:
		return
	
	var y_offset = base_y - global_position.y
	var estimated_layer = int(y_offset / tile_height)
	estimated_layer = clamp(estimated_layer, 0, 11)
	current_layer = estimated_layer
	z_index = current_layer

func get_layer_at_position(pos: Vector2) -> int:
	# Hitung layer di posisi tertentu
	var y_offset = base_y - pos.y
	var layer = int(y_offset / tile_height)
	return clamp(layer, 0, 11)

func try_jump():
	if is_jumping or is_attacking:
		return
	
	# Cek arah movement untuk tentukan target layer
	var direction = Vector2.ZERO
	
	if Input.is_key_pressed(KEY_W):
		direction.y = -1
	if Input.is_key_pressed(KEY_S):
		direction.y = 1
	if Input.is_key_pressed(KEY_A):
		direction.x = -1
	if Input.is_key_pressed(KEY_D):
		direction.x = 1
	
	if direction == Vector2.ZERO:
		return
	
	# Tentukan target layer
	var next_pos = global_position + (direction.normalized() * 32)  # 1 tile ahead
	var next_layer = get_layer_at_position(next_pos)
	
	# Cuma bisa jump kalau beda 1 layer
	if abs(next_layer - current_layer) != 1:
		return
	
	# Start jump
	is_jumping = true
	jump_timer = 0.0
	jump_start_y = global_position.y
	target_layer = next_layer
	sprite.play("jump_start")  # Kalau ada animasi jump
	
	# Move sedikit ke arah target
	velocity = direction.normalized() * SPEED * 0.5

func check_water_death():
	# Layer 11 = laut (sesuaikan dengan layer laut Anda)
	if current_layer == 11:
		die()

func attack():
	if is_attacking or is_jumping:
		return
	
	is_attacking = true
	attack_timer = ATTACK_DURATION
	velocity = Vector2.ZERO
	sprite.play("kicking")

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		
		if event.keycode == KEY_SPACE:  # SPACE untuk jump
			try_jump()
		
		elif event.keycode == KEY_ENTER:
			attack()
		
		elif event.keycode == KEY_E:
			throw_item()
		
		elif event.keycode == KEY_X:
			kick()

func update_animation():
	if is_attacking or is_jumping:
		return
	
	if velocity.length() > 10:
		sprite.play("running")
	else:
		sprite.play("idle")

func kick():
	if is_attacking or is_jumping:
		return
	is_attacking = true
	attack_timer = ATTACK_DURATION
	sprite.play("kicking")

func throw_item():
	if is_attacking or is_jumping:
		return
	is_attacking = true
	attack_timer = 0.4
	sprite.play("throwing")

func take_damage():
	sprite.play("hurt")

func die():
	sprite.play("daying")
	# Disable movement
	set_physics_process(false)
	
	# Optional: Restart setelah 2 detik
	await get_tree().create_timer(2.0).timeout
	get_tree().reload_current_scene()
