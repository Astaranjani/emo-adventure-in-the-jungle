extends Area2D

# Properties
var speed = 400.0
var direction = 1  # 1 = kanan, -1 = kiri
var lifetime = 3.0

func _ready():
	if direction < 0:
		scale.x = -1
	
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func _physics_process(delta):
	position.x += direction * speed * delta

# Fungsi ini otomatis dibuat saat connect signal
func _on_body_entered(body):
	# Kalau kena musuh
	if body.is_in_group("enemy"):
		if body.has_method("take_damage"):
			body.take_damage(10)
	
	# Destroy arrow
	queue_free()
