extends CharacterBody2D

@export var speed : int = 100
var direction : Vector2 = Vector2.ZERO

func _physics_process(delta: float) -> void:
	
	get_input()
	position += direction * speed * delta
	move_and_slide()
	
func get_input():
	direction = Input.get_vector('left','right','up','down')
