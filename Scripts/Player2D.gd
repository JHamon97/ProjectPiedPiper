class_name Player2D extends GridBody2D

func _physics_process(delta: float) -> void:
	if is_moving:
		return
	do_movement()

## Performs player movement and forces tail movement
func do_movement():
	get_tree().call_group("tail", "do_movement", current_direction)
	super()
