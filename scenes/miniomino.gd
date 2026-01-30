extends CharacterBody2D

@export var speed = 100.0
@export var accel = 10.0

var player: Node2D = null
@onready var sprite = $AnimatedSprite2D

func _ready():
	# Hubungkan sinyal dari DetectionArea secara otomatis
	$DetectionArea.body_entered.connect(_on_body_entered)
	$DetectionArea.body_exited.connect(_on_body_exited)
	sprite.play("idle")

func _physics_process(delta):
	if player:
		# Logika Mengejar: Cari arah ke posisi player
		var direction = (player.global_position - global_position).normalized()
		velocity = velocity.lerp(direction * speed, accel * delta)
		
		# Putar balik sprite (Flip) tergantung arah jalan
		if direction.x > 0:
			sprite.flip_h = false
		elif direction.x < 0:
			sprite.flip_h = true
			
		sprite.play("running") # Pastikan nama animasi sesuai dengan di SpriteFrames kamu
	else:
		# Logika Berhenti: Perlambat kecepatan sampai nol
		velocity = velocity.lerp(Vector2.ZERO, accel * delta)
		sprite.play("idle")
	
	move_and_slide()

func _on_body_entered(body):
	# Jika yang masuk area adalah Player (cek nama node atau group-nya)
	if body.name == "CharacterBody2D" or body.is_in_group("player"):
		player = body

func _on_body_exited(body):
	if body == player:
		player = null
