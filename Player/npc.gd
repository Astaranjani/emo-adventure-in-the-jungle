extends CharacterBody2D

@export var speed = 100.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var player = null
var is_chasing = false

@onready var sprite = $AnimatedSprite2D

func _physics_process(delta):
	# 1. Terapkan Gravitasi agar NPC jatuh ke tanah
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# 2. Logika Mendekati Player
	if is_chasing and player:
		# Hitung arah ke player (hanya horizontal x)
		var dir_x = 1 if player.global_position.x > global_position.x else -1
		velocity.x = dir_x * speed
		
		# Balik arah sprite dan putar animasi
		sprite.flip_h = dir_x < 0
		if sprite.animation != "walking": # Cek agar animasi tidak freeze
			sprite.play("walking")
	else:
		# Berhenti jika tidak mengejar
		velocity.x = move_toward(velocity.x, 0, speed)
		if is_on_floor() and sprite.animation != "idle":
			sprite.play("idle")
	
	move_and_slide()

# --- HUBUNGKAN SIGNAL body_entered DARI InteractionArea ---
func _on_interaction_area_body_entered(body: Node2D) -> void:
	# Cek apakah yang masuk adalah player (sesuaikan dengan nama di scene playground)
	if body.name == "BaseCharacter" or body.is_in_group("player"):
		player = body
		is_chasing = true

# --- HUBUNGKAN SIGNAL body_exited DARI InteractionArea ---
func _on_interaction_area_body_exited(body: Node2D) -> void:
	if body == player:
		player = null
		is_chasing = false
