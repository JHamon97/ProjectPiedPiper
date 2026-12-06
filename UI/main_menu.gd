extends Control
@onready var arrow = $Arrow

@onready var start_button = $Start
@onready var tutorial_button = $Tutorial
@onready var exit_button = $Exit
@onready var progress_circle = $Arrow/TextureProgressBar
@onready var timer = $Timer


@onready var note_detector = $"NoteDetector"
@onready var note_detector_threshold = $"NoteDetectorThreshold"
#@onready var ui_scene: PackedScene = preload("res://UI/Recorder_UI/FluteUI.tscn")
@onready var flute_spawn_point: Marker2D = $Marker2D

var speed = 0.3
const note_map = {
	"G": "ui_up",
#	"E": "ui_down",
	"F": "ui_down",
	"D": "ui_accept",
	"C#": "ui_accept"
}
#func _process(_delta: float) -> void:
	#print(PitchDetectorServer.current_frequency, " ", PitchDetectorServer.current_energy)
#var armed := false

func _ready() -> void:	
	start_button.grab_focus.call_deferred()
	note_detector.detect_note_started.connect(on_note_started)
	
	start_button.focus_entered.connect(func():
		move_arrow(start_button)
		)
		
	tutorial_button.focus_entered.connect(func(): 
		move_arrow(tutorial_button)
		)
		
	exit_button.focus_entered.connect(func():
		move_arrow(exit_button)
		)
		
#finds the correct direction in note map and puts values in note_input()
func on_note_started(event: NoteDetectEvent) -> void:
	print(Time.get_ticks_msec(), " STARTED ", event.note_name)
	var note = event.note_name
	print(note)
	if note in note_map:
		var note_direction = note_map[note]
		if note == "G":
			trigger_ui_action(note_direction, true)
			timer.stop()
			progress_circle.value = 0
			trigger_ui_action(note_direction, false)

		elif note == "F" or note == "E":
			trigger_ui_action(note_direction, true)
			timer.stop()
			progress_circle.value = 0
			trigger_ui_action(note_direction, false)
			
		
		elif note == "D" or note == "C#":
			print("trigger for the timer start.")
			timer.start()
			
	else:
		progress_circle.value = 0
		timer.stop()

func trigger_ui_action(action_name: String, pressed: bool) -> void:
	var event = InputEventAction.new()
	event.action = action_name # "ui_down", "ui_up", "ui_accept
	event.pressed = pressed
	event.strength = 1.0 if pressed else 0.0
	Input.parse_input_event(event)

func move_arrow(button: Control):
	var target_position = button.global_position

	target_position.x -= 10
#	target_position.y += button.size
	
	var tween = create_tween()
	
	tween.tween_property(arrow, "global_position", target_position, speed)

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file('res://testing_folder/testing_overworld.tscn')

func _on_tutorial_pressed() -> void:
	get_tree().change_scene_to_file('res://Tutorial/tutorial1.tscn')

func _on_exit_pressed() -> void:
	get_tree().quit()

func _on_timer_timeout():
	progress_circle.value += 10.00

func _on_texture_progress_bar_value_changed(value: float) -> void:
	if value >= progress_circle.max_value:
		do_action()

func do_action() -> void:
	print("Progress bar is full!")
	timer.stop()
	progress_circle.value = 0
	trigger_ui_action("ui_accept", true)
	await get_tree().process_frame
	trigger_ui_action("ui_accept", false)
