extends Node

const PAUSE_MENU = preload("res://scenes/ui/paused_menu.tscn")

@onready var timer = $Timer
@onready var  win_screen = $"../CanvasLayer/WinScreen"
@onready var loose_screen = $"../CanvasLayer/LooseScreen"

var pause_menu: Control
var game_duration = 505.0 / 11.0
var hour: float = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_tree().paused = false
	var core = get_tree().get_first_node_in_group("Core")
	core.died.connect(_on_core_died)
	timer.wait_time = game_duration
	timer.start()
	update_clock()



func _on_timer_timeout():
	hour += 1
	update_clock()
	if hour >= 11:
		end_game()
		return
	timer.start()


func update_clock():
	var clock = get_tree().get_first_node_in_group("Clock")
	clock.get_node("Label").text = "%02d:00" % int(hour)

func _on_core_died():
	get_tree().paused = true
	loose_screen.currenthour(hour)
	loose_screen.show()
func end_game():
	get_tree().paused = true
	win_screen.show()
