extends Control

@onready var Hoursplayed = get_node_or_null("VBoxContainer/Hoursplayed")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main/mainmenu.tscn")

func currenthour(hour: float):
	if Hoursplayed:
		Hoursplayed.text = str(int(hour))
