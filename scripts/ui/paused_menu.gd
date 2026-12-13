extends Control

@onready var main_menu = $MainMenu
@onready var settings_menu = $SettingsMenu
@onready var credits_menu = $Credits

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	settings_menu.hide()
	credits_menu.hide()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not event.is_echo():
		toggle_pause()
		
func toggle_pause():
	if get_tree().paused:
		resume()
	else:
		pause()
		
func pause():
	main_menu.show()
	settings_menu.hide()
	credits_menu.hide()
	
	show()
	get_tree().paused = true
func resume():
	main_menu.show()
	settings_menu.hide()
	credits_menu.hide()
	
	hide()
	get_tree().paused = false
func open_settings():
	main_menu.hide()
	settings_menu.show()
func close_settings():
	main_menu.show()
	settings_menu.hide()
func open_credits():
	main_menu.hide()
	credits_menu.show()
func close_credits():
	main_menu.show()
	credits_menu.hide()

func _on_resume_pressed() -> void:
	resume()

func _on_settings_pressed() -> void:
	open_settings()


func _on_back_button_pressed() -> void:
	close_settings()


func _on_credits_pressed() -> void:
	open_credits()


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main/mainmenu.tscn")


func _on_back_button_credits_pressed() -> void:
	close_credits()
