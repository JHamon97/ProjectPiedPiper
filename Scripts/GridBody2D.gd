class_name GridBody2D extends Area2D

const grid_size = 64

@export var speed : float ## Grids/second
@export var spawn_position : Vector2 ## Spawn position
@export var anim : AnimatedSprite2D ## Animation with 'left', 'right', 'up', 'down'
@export var is_player_controlled : bool
@export var collider : CollisionShape2D

var is_moving : bool = false
var previous_position : Vector2 = Vector2.RIGHT
var current_direction : Vector2 = Vector2.RIGHT ## current movement direction
var next_direction : Vector2 = Vector2.RIGHT ## player_controlled next direction
var movement_queue : Array[Vector2] = [Vector2.ZERO] ## 
var tween : Tween

func _ready() -> void:
	global_position = position.snapped(spawn_position * grid_size)

func  _unhandled_input(event: InputEvent) -> void:
	if is_player_controlled:
		next_direction = Input.get_vector("left_note", "right_note", "up_note", "down_note")

## Manages movement and animation
func do_movement() -> void:
	previous_position = position
	if is_player_controlled:
		if next_direction == Vector2.ZERO or current_direction + next_direction == Vector2.ZERO:
			pass
		else:
			current_direction = next_direction
	else:
		current_direction = Vector2.ZERO if movement_queue.is_empty() else movement_queue.pop_front()
	var target_position = position + (grid_size * current_direction)
	if tween:
		tween.kill()
	tween = create_tween()
	do_animation()
	is_moving = true
	tween.tween_property(self, "position", target_position, 1 / speed)
	tween.tween_callback(func(): is_moving = false)

## Manages animation, requires an 'up', 'down', 'left', and 'right' animations
func do_animation() -> void:
	if current_direction.y < 0:
		anim.play("up")
	if current_direction.y > 0:
		anim.play("down")
	if current_direction.x < 0:
		anim.play("left")
	if current_direction.x > 0:
		anim.play("right")
