extends CharacterBody2D
#class_name Rat2D extends GridBody2D

## processes collisions with the player
#func _on_area_entered(area : Area2D) -> void:
	#if is_in_group("tail"):
		##game over
		#return
	#get_tree().call_group("tail", "undo_movement")
	#add_to_group("tail")
#
### adds new movements and performs movement
#func do_movement(new_direction : Vector2 = Vector2.ZERO):
	#movement_queue.push_back(new_direction)
	#super()
#
### sends back to previous spot
#func undo_movement() -> void:
	#var reverse_time
	#if tween:
		#reverse_time = (1 / speed) - tween.get_total_elapsed_time()
		#tween.kill()
	#else:
		#reverse_time = 0.0
	#tween = create_tween()
	#is_moving = true
	#movement_queue.push_front(current_direction)
	#tween.tween_property(self, "position", previous_position, reverse_time)
	#tween.tween_callback(func(): is_moving = false)
	
