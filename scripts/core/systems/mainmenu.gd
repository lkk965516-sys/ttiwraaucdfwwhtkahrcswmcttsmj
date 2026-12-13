extends Node2D
@export var ssfx: AudioStreamPlayer
@onready var difficulty = $Root/Panel/MarginContainer/VBoxContainer/Difficulty/Difficulty_text
@onready var settings = $Root/SettingsMenu
var button_type = null
var order = 0
#To-do list
#-bg art
#-button art (normal,hover,pressed,all difficulty sprites)
#-sfx
#-title art
#-Transitions

func _ready():
	preload("res://scenes/main/main.tscn")
	process_mode = Node.PROCESS_MODE_ALWAYS
	var order = 0
	difficulty.add_theme_color_override("font_color", Color(0.0, 1.0, 0.0, 1.0))
	settings.hide()
	close_tutorial()

func _on_start_pressed() -> void:
	button_type = "Play"
	ssfx.play()
	await get_tree().create_timer(0.5).timeout
	get_tree().change_scene_to_file("res://scenes/main/main.tscn") #put game scene here
	


func _on_settings_pressed() -> void:
	
	button_type = "Settings"
	$FadeTransition.show()
	$FadeTransition/Fade_timer.start()
	$FadeTransition/AnimationPlayer.play("Fade_in")
	ssfx.play()

	open_settings()

func _on_quit_pressed() -> void:
	button_type = "Quit"
	$FadeTransition.show()
	$FadeTransition/Fade_timer.start()
	$FadeTransition/AnimationPlayer.play("Fade_out")
	ssfx.play()
	await ssfx.finished
	open_turorial()


func _on_difficulty_pressed() -> void:
	order += 1
	ssfx.play()
	if order == 1:
		difficulty.text = "< Hard >"
		NewAutoloadScript.state = NewAutoloadScript.State.HARD
	if order == 2:
		difficulty.text = "< Easy >"
		NewAutoloadScript.state = NewAutoloadScript.State.EASY
	if order == 3:
		difficulty.text = "< Medium >"
		NewAutoloadScript.state = NewAutoloadScript.State.MEDIUM
		order = 0

func back_from_settings_pressed()-> void:
	close_settings()

func open_settings():
	settings.show()

func close_settings():
	settings.hide()


func _on_back_tutorial_pressed() -> void:
	close_tutorial()


func close_tutorial():
	ssfx.play()
	$Root/Tutorial.hide()
func open_turorial():
	$Root/Tutorial.show()
