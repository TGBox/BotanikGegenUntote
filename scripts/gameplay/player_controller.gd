extends CharacterBody2D

## Simple delta-time 2D player movement controller.

@export var move_speed: float = 280.0


func _physics_process(_delta: float) -> void:
	var input_direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = GameState.compute_velocity_2d(input_direction, move_speed)
	move_and_slide()
