extends CharacterBody2D
#all of this can be replaced by April
@onready var sprite: Sprite2D = $Sprite2D

var _target_pos: Vector2

var is_claimed : bool = false

var movements : Array = []
func _ready():
	add_to_group("tail")
	_target_pos = global_position
	
func do_movement(new_direction: Vector2 = Vector2.ZERO):
	movements.push_back(new_direction)
	##added##
	if movements.is_empty():
		return
	var direction = movements.pop_front()
	
	_target_pos = global_position + (direction * 32)
	
func set_up(sprite_texture: String) -> void:
	while !sprite:
		await get_tree().phystics_frame
	sprite.texture = load(sprite_texture)

func _physics_process(delta: float) -> void:
	if global_position != _target_pos:
		var dir: Vector2 = (_target_pos - global_position).normalized()
		if dir.x != 0:
			sprite.flip_h = dir.x < 0
		
		global_position = global_position.move_toward(
			_target_pos,
			32.0 * 5.0 * delta
		)
