extends CheckBox

func _ready() -> void:
	button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	toggled.connect(_on_fullscreen_checkbox_toggled)
	
func _on_fullscreen_checkbox_toggled(toggled_on: bool) -> void:
	if toggled_on:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			
