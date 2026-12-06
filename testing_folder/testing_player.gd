extends GridBody2D

@onready var note_sprite = $AnimatedSprite2D2
@onready var note_detector = $"../NoteDetector"
func _ready():
	note_detector.detect_note_started.connect(on_note_started)

func _physics_process(delta: float) -> void:
	if is_moving:
		return
	do_movement()
#	play_note_sprite()

## Performs player movement and forces tail movement
func do_movement():
	get_tree().call_group("tail", "do_movement", current_direction)
	super()
#play_note_sprite():
#	animated_sprite_direction.play("G#right")
