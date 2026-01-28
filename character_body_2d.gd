extends CharacterBody2D

# Properti grid
var grid_size = 64
var current_grid_pos = Vector2i(0, 0)
var facing_direction = Vector2i.RIGHT
var is_executing = false
var move_cooldown = 0.0
var cooldown_time = 0.25

# Referensi
@onready var sprite = $AnimatedSprite2D

func _ready():
	position = grid_to_pixel(current_grid_pos)
	sprite.play("idle")
	sprite.speed_scale = 1.5

func _process(delta):
	# Kurangi cooldown
	if move_cooldown > 0:
		move_cooldown -= delta
	
	# Movement continuous (hold button)
	if move_cooldown <= 0 and not is_executing:
		# W = Maju
		if Input.is_key_pressed(KEY_W):
			move_forward_instant()
			move_cooldown = cooldown_time
		# S = Mundur
		elif Input.is_key_pressed(KEY_S):
			move_backward_instant()
			move_cooldown = cooldown_time

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		# A = Belok kiri
		if event.keycode == KEY_A:
			turn_left()
		
		# D = Belok kanan
		elif event.keycode == KEY_D:
			turn_right()
		
		# Arrow Up atau Shift = Jump
		elif event.keycode == KEY_UP or event.keycode == KEY_SHIFT:
			jump()
		
		# Space = Shoot
		elif event.keycode == KEY_SPACE:
			shoot()
		
		# X = Kick
		elif event.keycode == KEY_X:
			kick()
		
		# E = Throw
		elif event.keycode == KEY_E:
			throw_item()

func grid_to_pixel(grid_pos: Vector2i) -> Vector2:
	return Vector2(
		grid_pos.x * grid_size + grid_size / 2.0,
		grid_pos.y * grid_size + grid_size / 2.0
	)

func move_forward_instant():
	if is_executing:
		return
	is_executing = true
	
	current_grid_pos += facing_direction
	var target_pos = grid_to_pixel(current_grid_pos)
	
	sprite.play("running")
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "position", target_pos, 0.2)
	await tween.finished
	
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_S):
		sprite.play("running")
	else:
		sprite.play("idle")
	
	is_executing = false

func move_backward_instant():
	if is_executing:
		return
	is_executing = true
	
	current_grid_pos -= facing_direction
	var target_pos = grid_to_pixel(current_grid_pos)
	
	sprite.play("running")
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "position", target_pos, 0.2)
	await tween.finished
	
	if Input.is_key_pressed(KEY_S):
		sprite.play("running")
	else:
		sprite.play("idle")
	
	is_executing = false

func move_forward():
	if is_executing:
		return
	is_executing = true
	
	current_grid_pos += facing_direction
	var target_pos = grid_to_pixel(current_grid_pos)
	
	sprite.play("running")
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "position", target_pos, 0.3)
	await tween.finished
	
	sprite.play("idle")
	is_executing = false

func walk():
	if is_executing:
		return
	is_executing = true
	
	current_grid_pos += facing_direction
	var target_pos = grid_to_pixel(current_grid_pos)
	
	sprite.play("walking")
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position", target_pos, 0.5)
	await tween.finished
	
	sprite.play("idle")
	is_executing = false

func slide():
	if is_executing:
		return
	is_executing = true
	
	current_grid_pos += facing_direction * 2
	var target_pos = grid_to_pixel(current_grid_pos)
	
	sprite.play("sliding")
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position", target_pos, 0.3)
	await tween.finished
	
	sprite.play("idle")
	is_executing = false

func turn_left():
	if is_executing:
		return
	is_executing = true
	
	var new_direction = Vector2i(-facing_direction.y, facing_direction.x)
	facing_direction = new_direction
	update_sprite_direction()
	
	await get_tree().create_timer(0.15).timeout
	is_executing = false

func turn_right():
	if is_executing:
		return
	is_executing = true
	
	var new_direction = Vector2i(facing_direction.y, -facing_direction.x)
	facing_direction = new_direction
	update_sprite_direction()
	
	await get_tree().create_timer(0.15).timeout
	is_executing = false

func update_sprite_direction():
	if facing_direction == Vector2i.LEFT or facing_direction == Vector2i(-1, 0):
		sprite.flip_h = true
	elif facing_direction == Vector2i.RIGHT or facing_direction == Vector2i(1, 0):
		sprite.flip_h = false

func jump():
	if is_executing:
		return
	is_executing = true
	
	sprite.play("jump_start")
	await get_tree().create_timer(0.15).timeout
	
	sprite.play("jump_loop")
	current_grid_pos += facing_direction
	var target_pos = grid_to_pixel(current_grid_pos)
	var jump_height = 40
	
	var tween_up = create_tween()
	tween_up.set_ease(Tween.EASE_OUT)
	tween_up.set_trans(Tween.TRANS_QUAD)
	tween_up.tween_property(self, "position:y", position.y - jump_height, 0.2)
	
	var tween_x = create_tween()
	tween_x.set_ease(Tween.EASE_IN_OUT)
	tween_x.tween_property(self, "position:x", target_pos.x, 0.4)
	
	await tween_up.finished
	
	var tween_down = create_tween()
	tween_down.set_ease(Tween.EASE_IN)
	tween_down.set_trans(Tween.TRANS_QUAD)
	tween_down.tween_property(self, "position:y", target_pos.y, 0.2)
	await tween_down.finished
	
	sprite.play("idle")
	is_executing = false

func kick():
	if is_executing:
		return
	is_executing = true
	
	sprite.play("kicking")
	await get_tree().create_timer(0.4).timeout
	sprite.play("idle")
	is_executing = false

func shoot():
	if is_executing:
		return
	is_executing = true
	
	sprite.play("shooting")
	await get_tree().create_timer(0.3).timeout
	sprite.play("idle")
	is_executing = false

func shoot_in_air():
	if is_executing:
		return
	is_executing = true
	
	sprite.play("shooting_in_the_air")
	await get_tree().create_timer(0.4).timeout
	sprite.play("idle")
	is_executing = false

func run_shoot():
	if is_executing:
		return
	is_executing = true
	
	sprite.play("run_shooting")
	current_grid_pos += facing_direction
	var target_pos = grid_to_pixel(current_grid_pos)
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position", target_pos, 0.4)
	await tween.finished
	
	sprite.play("idle")
	is_executing = false

func throw_item():
	if is_executing:
		return
	is_executing = true
	
	sprite.play("throwing")
	await get_tree().create_timer(0.4).timeout
	sprite.play("idle")
	is_executing = false

func throw_in_air():
	if is_executing:
		return
	is_executing = true
	
	sprite.play("throwing_in_the_air")
	await get_tree().create_timer(0.4).timeout
	sprite.play("idle")
	is_executing = false

func run_throw():
	if is_executing:
		return
	is_executing = true
	
	sprite.play("run_throwing")
	current_grid_pos += facing_direction
	var target_pos = grid_to_pixel(current_grid_pos)
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position", target_pos, 0.4)
	await tween.finished
	
	sprite.play("idle")
	is_executing = false

func take_damage():
	if is_executing:
		return
	is_executing = true
	
	sprite.play("hurt")
	await get_tree().create_timer(0.3).timeout
	sprite.play("idle")
	is_executing = false

func die():
	if is_executing:
		return
	is_executing = true
	
	sprite.play("daying")
	await get_tree().create_timer(1.0).timeout
	is_executing = false

func fall_down():
	if is_executing:
		return
	is_executing = true
	
	sprite.play("falling_down")
	var fall_pos = position
	fall_pos.y += 100
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(self, "position", fall_pos, 0.5)
	await tween.finished
	
	is_executing = false

func idle_blink():
	sprite.play("idle_blinking")
	await get_tree().create_timer(0.8).timeout
	sprite.play("idle")

func reset_position(start_pos: Vector2i):
	current_grid_pos = start_pos
	position = grid_to_pixel(current_grid_pos)
	facing_direction = Vector2i.RIGHT
	sprite.flip_h = false
	sprite.play("idle")
	is_executing = false

func can_move() -> bool:
	return !is_executing
