extends CharacterBody2D

@export var speed = 80.0
@export var detection_range = 150.0
@export var tile_height = 8  # Untuk isometric 32×16

var player = null
var is_chasing = false
var base_y = 0

@onready var sprite = $AnimatedSprite2D

func _ready():
	base_y = global_position.y
	# Play idle animation saat start
	if sprite.sprite_frames.has_animation("idle"):
		sprite.play("idle")

func _physics_process(delta):
	if is_chasing and player:
		# Hitung arah ke player
		var direction = (player.global_position - global_position).normalized()
		
		# Movement
		velocity.x = direction.x * speed
		velocity.y = direction.y * speed * 0.3  # Lebih lambat di Y
		
		# Flip sprite
		if direction.x != 0:
			sprite.flip_h = direction.x < 0
		
		# Play RUNNING animation
		if sprite.animation != "running":
			sprite.play("running")
	else:
		# Stop movement
		velocity = velocity.move_toward(Vector2.ZERO, speed)
		
		# Play IDLE animation
		if velocity.length() < 10 and sprite.animation != "idle":
			sprite.play("idle")
	
	move_and_slide()
	adjust_height_for_tiles()

func adjust_height_for_tiles():
	var y_offset = base_y - global_position.y
	var estimated_layer = int(y_offset / tile_height)
	estimated_layer = clamp(estimated_layer, 0, 11)
	z_index = estimated_layer

func _on_interaction_area_body_entered(body: Node2D) -> void:
	print("Body entered: ", body.name)
	if body.name == "BaseCharacter" or body.is_in_group("player"):
		player = body
		is_chasing = true
		print("✅ Player detected! Chasing...")

func _on_interaction_area_body_exited(body: Node2D) -> void:
	print("Body exited: ", body.name)
	if body == player:
		player = null
		is_chasing = false
		print("❌ Player left. Stop chasing.")
