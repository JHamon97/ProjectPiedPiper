class_name GridBody2D extends Area2D

const grid_size = 64
const note_map = {
	"A#": "left_note",
	"B": "left_note",
	"G#": "right_note",
	"G": "up_note",
	"F": "down_note"
	}

@onready var ui_scene: PackedScene = preload("res://UI/Recorder_UI/FluteUI.tscn")
@onready var rat_spawn: PackedScene = preload("res://testing_folder/test_rat.tscn")
#@onready var flute_spawn_point: Marker2D = $Marker2D

@export var speed : float ## Grids/second
@export var spawn_position : Vector2 ## Spawn position
@onready var anim : AnimatedSprite2D = $AnimatedSprite2D # Animation with 'left', 'right', 'up', 'down'
#@export var anim : AnimatedSprite2D ## Animation with 'left', 'right', 'up', 'down'
@export var is_player_controlled : bool
@export var collider : CollisionShape2D

var is_moving : bool = false
var previous_position : Vector2 = Vector2.RIGHT
var current_direction : Vector2 = Vector2.RIGHT ## current movement direction
var next_direction : Vector2 = Vector2.RIGHT ## player_controlled next direction
var movement_queue : Array[Vector2] = [Vector2.ZERO] ## 
var tween : Tween
var old_note_direction = "NULL"

func _ready() -> void:
	global_position = position.snapped(spawn_position * grid_size)
	rat_spawn_method()



func on_note_started(event: NoteDetectEvent) -> void:
	var note = event.note_name
	print("Note detected: ", note)

	#Nested if statement, I dont like it but it works.
	#This shuts "unpresses" finished notes and begins new ones.
	#Also controls player movement.
	
	if note in note_map:
		var note_direction = note_map[note]
		if old_note_direction == "NULL":
			note_input(note_direction, true)
			old_note_direction = note_direction
		elif old_note_direction == "left_note" and note_direction == "right_note" or old_note_direction == "right_note" and note_direction == "left_note":
			#note_input(note_direction, false)
			pass
		elif old_note_direction == "up_note" and note_direction == "down_note" or old_note_direction == "down_note" and note_direction == "up_note":
			#note_input(note_direction, false)
			pass
		elif note_direction != old_note_direction:
			note_input(old_note_direction, false)
			note_input(note_direction, true)
			old_note_direction = note_direction
		else:
			note_input(note_direction, true)
			old_note_direction = note_direction
	else:
		pass

#Parses information in the parse_input_event. Makes custom input_map possible
func note_input(note_direction: String, is_pressed: bool) -> void:
	var event = InputEventAction.new()
	
	# Set as action_name, pressed.
	event.action = note_direction
	event.pressed = is_pressed
	
	Input.parse_input_event(event)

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

func rat_spawn_method():
	var instance := rat_spawn.instantiate()
	add_child(instance)
	instance.add_to_group("tail")
	
