extends CharacterBody2D

# === MOVEMENT SETTINGS ===
const SPEED = 200.0
const JUMP_VELOCITY = -800.0
const HIGH_JUMP_VELOCITY = -1000.0
const SLIDE_SPEED = 350.0
const SLIDE_DURATION = 0.5
const ATTACK_DURATION = 0.4

# === PRELOAD ===
const ARROW_SCENE = preload("res://scenes/arrow.tscn")

# === STATE ===
var is_sliding = false
var slide_timer = 0.0
var slide_direction = 1
var is_attacking = false
var attack_timer = 0.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

# === REFERENCES ===
@onready var sprite = $AnimatedSprite2D

func _ready():
	sprite.play("idle")
	sprite.speed_scale = 1.5

func _physics_process(delta):
	# Handle attack timer
	if is_attacking:
		attack_timer -= delta
		if attack_timer <= 0:
			is_attacking = false
			sprite.play("idle")
	
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# Handle sliding
	if is_sliding:
		handle_slide(delta)
		move_and_slide()
		return
	
	# Handle attacking
	if is_attacking:
		velocity.x = 0
		move_and_slide()
		return
	
	# Handle jump
	handle_jump()
	
	# Handle horizontal movement
	handle_movement()
	
	# Update animation
	update_animation()
	
	# Move character
	move_and_slide()

func handle_movement():
	var direction = 0
	
	if Input.is_key_pressed(KEY_A):
		direction = -1
	elif Input.is_key_pressed(KEY_D):
		direction = 1
	
	if direction != 0:
		velocity.x = direction * SPEED
		sprite.flip_h = (direction < 0)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

func handle_jump():
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		if Input.is_key_pressed(KEY_SHIFT):
			velocity.y = HIGH_JUMP_VELOCITY
		else:
			velocity.y = JUMP_VELOCITY
		sprite.play("jump_start")

func start_slide(direction_input):
	if not is_on_floor() or is_sliding or is_attacking:
		return
	
	is_sliding = true
	slide_timer = SLIDE_DURATION
	slide_direction = direction_input
	sprite.play("sliding")

func handle_slide(delta):
	slide_timer -= delta
	velocity.x = slide_direction * SLIDE_SPEED
	
	if slide_timer <= 0:
		is_sliding = false
		sprite.play("idle")

func attack():
	if is_attacking or is_sliding:
		return
	
	is_attacking = true
	attack_timer = ATTACK_DURATION
	velocity.x = 0
	sprite.play("kicking")

func shoot():
	if is_attacking or is_sliding:
		return
	
	is_attacking = true
	attack_timer = 0.3
	sprite.play("shooting")
	
	await get_tree().create_timer(0.1).timeout
	spawn_arrow()

func spawn_arrow():
	var arrow = ARROW_SCENE.instantiate()
	
	# Gunakan global_position agar posisi panah 100% akurat di layar game
	var spawn_pos = global_position 
	
	# Atur offset sedikit ke depan dan sesuaikan tinggi panah (Y)
	# Ubah angka -10 jika panah masih terlalu tinggi atau rendah dari tangan
	var height_offset = -10 
	var forward_offset = 30
	
	if sprite.flip_h:
		arrow.direction = -1
		arrow.global_position = spawn_pos + Vector2(-forward_offset, height_offset)
	else:
		arrow.direction = 1
		arrow.global_position = spawn_pos + Vector2(forward_offset, height_offset)
	
	get_parent().add_child(arrow)

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		
		if event.keycode == KEY_ENTER:
			attack()
		
		elif event.keycode == KEY_Q:
			shoot()
		
		elif event.keycode == KEY_RIGHT:
			if Input.is_key_pressed(KEY_D):
				start_slide(1)
		
		elif event.keycode == KEY_LEFT:
			if Input.is_key_pressed(KEY_A):
				start_slide(-1)
		
		elif event.keycode == KEY_E:
			throw_item()
		
		elif event.keycode == KEY_X:
			kick()

func update_animation():
	if is_attacking or is_sliding:
		return
	
	if not is_on_floor():
		if velocity.y < 0:
			sprite.play("jump_loop")
		else:
			sprite.play("falling_down")
	elif velocity.x != 0:
		sprite.play("running")
	else:
		sprite.play("idle")

func kick():
	if is_attacking or is_sliding:
		return
	is_attacking = true
	attack_timer = ATTACK_DURATION
	sprite.play("kicking")

func throw_item():
	if is_attacking or is_sliding:
		return
	is_attacking = true
	attack_timer = 0.4
	sprite.play("throwing")

func take_damage():
	sprite.play("hurt")

func die():
	sprite.play("daying")
