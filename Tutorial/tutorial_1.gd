extends Node2D
@onready var tutorial_note_detector = $"TutorialNoteDetector"
@onready var BlankFlute = $"BlankFlute"
@onready var flute_spawn_point: Marker2D = $MarkerFlute2D
@onready var label: Label = $CanvasLayer/Label
@onready var animated_sprite_direction = $TutorialNotes
@onready var animated_sprite_player = $Path2D/PathFollow2D/TutorialPlayer
@onready var pathway = $Path2D/PathFollow2D
@onready var tutorial_progress_circle = $CanvasLayer/Control/TextureProgressBar
#@onready var selector = $CanvasLayer/Sprite2D
@onready var button = $CanvasLayer/Control/Button
@onready var buttons_tutorial = $CanvasLayer/Control
@onready var tutorial_timer = $Timer
@onready var ui_scene: PackedScene = preload("res://UI/Recorder_UI/FluteUI.tscn")


const A_sharp_flute = preload('res://Sprites/note_sprites_godot/A#_flute.png')
const G_sharp_flute = preload('res://Sprites/note_sprites_godot/G#_flute.png')
const G_flute = preload('res://Sprites/note_sprites_godot/G_flute.png')
const F_flute = preload('res://Sprites/note_sprites_godot/F_flute.png')
const D_flute = preload('res://Sprites/note_sprites_godot/D_flute.png')
const blank_flute = preload('res://Sprites/note_sprites_godot/blank_flute.png')


var current_step: int = 0
var required_action: String = ""

#this is to prevent ghost while loops
var current_flute_id: int = 0

var steps: Array[Dictionary] = [
	{
		'text' : 'Play an A# note',
		'note' : 'A#',
		'texture' : A_sharp_flute,
		'note_direction': 'A#left',
		'player_direction': 'left',
		'progress_ratio': 0.00,
		'move_direction': Vector2 (-1, 0),
		'show_button': false,
		'start_end': false
	},
		{
		'text' : 'Play an F note',
		'note' : 'F',
		'texture' : F_flute,
		'note_direction': 'Fdown',
		'player_direction': 'down',
		'progress_ratio': 0.25,
		'move_direction': Vector2 (0, -1),
		'show_button': false,
		'start_end': false
		
	},
		{
		'text' : 'Play an G# note',
		'note' : 'G#',
		'texture' : G_sharp_flute,
		'note_direction': 'G#right',
		'player_direction': 'right',
		'progress_ratio': 0.50,
		'move_direction': Vector2 (1, 0),
		'show_button': false,
		'start_end': false
	},
		{
		'text' : 'Play an G note',
		'note' : 'G',
		'texture' : G_flute,
		'note_direction': 'Gup',
		'player_direction': 'up',
		'progress_ratio': 0.75,
		'move_direction': Vector2 (0, 1),
		'show_button': false,
		'start_end': false
	},
	{	'text' : 'Play a D note to leave.',
		'note' : 'D',
		'texture' : D_flute,
		'note_direction': '',
		'player_direction': '',
		'progress_ratio': 1.00,
		'move_direction': Vector2 (0, 1),
		'show_button': true,
		'start_end': false
		},
		{'text' : 'Goodbye!',
		'note' : '',
		'texture' : blank_flute,
		'note_direction': '',
		'player_direction': '',
		'progress_ratio': 1.00,
		'move_direction': Vector2 (0, 1),
		'show_button': true,
		'start_end': true
		},
]
func _ready() -> void:
	
	for method in tutorial_note_detector.get_method_list():
		print(method["name"])
	#launches live FluteUI
	var instance := ui_scene.instantiate()
	add_child(instance)
	instance.global_position = flute_spawn_point.global_position
	
	#starts listening
	tutorial_note_detector.detect_note_started.connect(on_note_started)
	start_step(0)

#finds the correct direction in note map and puts values in note_input()
func on_note_started(event: NoteDetectEvent) -> void:
	var step_data = steps[current_step]
	var tutorial_note = event.note_name
	#print("Note detected: ", note)
	if tutorial_note == step_data['note']:
		animated_sprite_direction.visible = true
		animated_sprite_direction.play(step_data['note_direction'])
		advance_step()
	
func start_step(index : int):
	var while_id: int = current_flute_id
	
	#when index exceeds size of array, tutorial closes
	print('advanced_step has fired')
	current_step = index
	var step_data = steps[current_step]
	
	#this if statements ends the tutorial
	if step_data['start_end'] == true:
		print('end_tutorial() tirggered')
		start_timer()
		return
	#assigns label from array to Label child node
	label.text = step_data['text']
	
	if step_data['show_button'] == true:
		reveal_button()
	
	
	#starts flashing loop
	while current_step == while_id:
		BlankFlute.texture = step_data['texture']
		await get_tree().create_timer(0.75).timeout
		
		#this will break loop if these two varables dont match
		if current_flute_id != while_id:
			break
		BlankFlute.texture = blank_flute
		await get_tree().create_timer(0.75).timeout
	

	print(while_id)
func advance_step():
	var step_data = steps[current_step]
	BlankFlute.texture = blank_flute
	var player_direction = step_data['player_direction']
	
	#this will shut down the current while loop
	#so we dont have multiple loops going on at once
	player_movement()
	animated_sprite_player.play(player_direction)
	current_flute_id += 1
	start_step(current_step + 1)

var can_move = false	
func player_movement():
	can_move = true

#speed of player
const speed = 0.25
var is_moving: bool = true

func _process(delta: float) -> void:
	var step_data = steps[current_step]
	if pathway.progress_ratio >= step_data['progress_ratio']:
		can_move = false
	if can_move == true:
		pathway.progress_ratio += delta * speed


#beyond this point is timer/progress_bar/endtutorial functions
func start_timer():
	tutorial_timer.start()
	
func _on_texture_progress_bar_value_changed(value: float) -> void:
	if value >= tutorial_progress_circle.max_value:
		end_tutorial()
		
func _on_timer_timeout():
	tutorial_progress_circle.value += 10.00

func reveal_button():
	buttons_tutorial.show()
func end_tutorial():
	tutorial_timer.stop()
	tutorial_note_detector.detect_note_started.disconnect(on_note_started)
	#print("tutorial has ended")
	get_tree().change_scene_to_file('res://UI/main_menu.tscn')
