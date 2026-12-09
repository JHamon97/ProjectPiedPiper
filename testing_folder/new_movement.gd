class_name GridBody2D extends Area2D

const grid_size = 64
const note_map = {
	"A#": "left_note",
	"B": "left_note",
	"G#": "right_note",
	"G": "up_note",
	"F": "down_note"
	}
	
#@onready var note_detector = $"NoteDetector"

@onready var ui_scene: PackedScene = preload("res://UI/Recorder_UI/FluteUI.tscn")
@onready var flute_spawn_point: Marker2D = $Marker2D
@onready var animated_sprite_direction: AnimatedSprite2D = $AnimatedSprite2D2
@onready var label = $Label

#new code
@export var dot_scene: PackedScene = preload("res://testing_folder/dot.tscn")
@export var player: GridBody2D
@export var grid_cells := Vector2i(12,12)
@export var grid_origin := Vector2.ZERO 

@export var speed : float ## Grids/second
@export var spawn_position : Vector2 ## Spawn position
@onready var anim : AnimatedSprite2D = $AnimatedSprite2D # Animation with 'left', 'right', 'up', 'down'
@export var is_player_controlled : bool
@export var collider : CollisionShape2D

var dot: Area2D

var is_moving : bool = false
#var starting_position : 
var previous_position : Vector2 = Vector2.RIGHT
var current_direction : Vector2 = Vector2.RIGHT ## current movement direction
var next_direction : Vector2 = Vector2.RIGHT ## player_controlled next direction
var movement_queue : Array[Vector2] = [Vector2.ZERO] ## 
var tween : Tween
var old_note_direction = "NULL"
var is_out_of_bounds = false
var has_spawned = false
var start_position = Vector2(260,260)
var score = 0

func _ready() -> void:
	global_position = position.snapped(spawn_position * grid_size)
	start_position = global_position
	var instance := ui_scene.instantiate()
	add_child(instance)
	instance.global_position = flute_spawn_point.global_position
	
	dot = dot_scene.instantiate()
	add_child(dot)
	dot.collected.connect(spawn_dot)
	dot.collected.connect(add_point)
	spawn_dot()
	
	label.text = "Total score = 0 / 10"

func on_note_started(event: NoteDetectEvent) -> void:
	var note = event.note_name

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
		animated_sprite_direction.play("Gup")
	if current_direction.y > 0:
		anim.play("down")
		animated_sprite_direction.play("Fdown")
	if current_direction.x < 0:
		anim.play("left")
		animated_sprite_direction.play("A#left")
	if current_direction.x > 0:
		anim.play("right")
		animated_sprite_direction.play("G#right")

func spawn_dot() -> void: #added
	var player_cell := Vector2i(((player.global_position - grid_origin) / grid_size).round())
	var cell := player_cell
	while cell == player_cell:
		cell = Vector2i(randi() % grid_cells.x, randi() % grid_cells.y)
	dot.global_position = grid_origin + Vector2(cell) * grid_size

func reset_to_start() -> void:
	if tween:
		tween.kill()
	global_position = start_position
	current_direction = Vector2.RIGHT
	next_direction = Vector2.RIGHT
	is_moving = false

func add_point():
	score += 1
	label.text = "Total score %d / 10" % score
	if score >= 10:
		label.text = "Congrats!"
		await get_tree().create_timer(2.0).timeout # Waits for 2 seconds
		get_tree().change_scene_to_file('res://UI/main_menu.tscn')
	
