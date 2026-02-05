extends Area2D

@export var speed := 400.0
@export var direction := 1
@export var lifetime := 3.0
@export var damage := 10

var dead := false

func _ready():
	if direction < 0:
		scale.x = -1

	await get_tree().create_timer(lifetime).timeout
	if not dead:
		queue_free()

func _physics_process(delta):
	position.x += direction * speed * delta

func _on_body_entered(body):
	hit(body)

func _on_area_entered(area):
	hit(area)

func hit(target):
	if dead:
		return
	dead = true

	if target.is_in_group("enemy") or target.is_in_group("player"):
		if target.has_method("take_damage"):
			target.take_damage(damage)

	queue_free()
