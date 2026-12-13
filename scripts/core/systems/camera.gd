extends Camera2D


@export var camera_speed: float = 3.0

var upper_y: float = -500
var lower_y: float = 650
var cutoff: float = 0.05


var target_y: float = -540
var current_y: float = -540
var version = ProjectSettings.get_setting("application/config/version")

func _ready() -> void:
	global_position = Vector2(0, lower_y)
	$Control/Label.text = str(version)
	
func _process(delta: float) -> void:
	check_mouse_position()
	 	
	current_y = lerp(
		current_y,
		target_y,
		1.0 - exp(-camera_speed * delta)
	)
	global_position = Vector2(0, current_y)
	
func check_mouse_position():
	var mouse_y = get_viewport().get_mouse_position().y
	var screen_height = get_viewport_rect().size.y
	
	if mouse_y < screen_height * cutoff:
		target_y = upper_y
		
	elif mouse_y  > screen_height * (1 - cutoff):
		target_y = lower_y
