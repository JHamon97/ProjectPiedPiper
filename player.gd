
class_name Player extends CharacterBody2D
const speed:int = 0.25
const grid_size = 64
#const RAT_SCENE_PRELOD = preload("res://raAt.tscn")

var current_direction: Vector2 = Vector2.RIGHT  # Starting direction
var next_direction: Vector2 = Vector2.RIGHT     # Buffered next direction
#var followers: Array[Node2D] = []
#var distance_spacing: int = 1
#var _trail_points: Array[Vector2] = []

#var current_direction: Vector2 = Vector2.RIGHT  # Starting direction
#var next_direction: Vector2 = Vector2.RIGHT  

@onready var animated_sprite_player = $AnimatedSprite2D
@onready var animated_sprite_direction = $Note_direction

func _ready() -> void:
	position = position.snapped(Vector2.ONE * grid_size)
#	spawn_follower("")
	direction_loop()


func  _unhandled_input(event: InputEvent) -> void:
	next_direction = Input.get_vector("left_note", "right_note", "up_note", "down_note")


func direction_loop() -> void:
	while true:
		current_direction = next_direction
		if current_direction.y == 1:
			animated_sprite_player.play("down")
			animated_sprite_direction.play("Fdown")
#			follower_logic()
		elif current_direction.y == -1:
			animated_sprite_player.play("up")
			animated_sprite_direction.play("Gup")
#			follower_logic()
		elif current_direction.x == -1:
			animated_sprite_player.play("left")
			animated_sprite_direction.play("A#left")
#			follower_logic()
		elif current_direction.x == 1:
			animated_sprite_player.play("right")
			animated_sprite_direction.play("G#right")
#			follower_logic()
		await grid_move()

func grid_move() -> void:
	var target_position = position + (grid_size * current_direction)
	var tween = create_tween()
	tween.tween_property(self, "position", target_position, 0.5)
	await tween.finished
