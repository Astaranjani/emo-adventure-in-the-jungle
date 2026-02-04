extends CharacterBody2D

@export var speed = 100.0

@onready var sprite = $Sprite2D
@onready var anim_player = $AnimationPlayer

func _physics_process(delta):
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	if direction != Vector2.ZERO:
		velocity = direction * speed
		
		# Deteksi arah dan play animasi yang sesuai
		var angle = direction.angle()
		
		if angle >= -PI/8 and angle < PI/8:
			anim_player.play("walk_E")  # East
		elif angle >= PI/8 and angle < 3*PI/8:
			anim_player.play("walk_SE") # SouthEast
		elif angle >= 3*PI/8 and angle < 5*PI/8:
			anim_player.play("walk_S")  # South
		elif angle >= 5*PI/8 and angle < 7*PI/8:
			anim_player.play("walk_SW") # SouthWest
		else:
			anim_player.play("walk_W")  # West dst...
			
	else:
		velocity = Vector2.ZERO
		anim_player.stop()
	
	move_and_slide()
