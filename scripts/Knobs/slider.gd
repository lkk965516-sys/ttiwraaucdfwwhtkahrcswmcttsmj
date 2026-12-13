extends Node2D
signal sliderposition(value: float)
signal cranked_up
signal imfixed(node_name: Node)
signal imbroken(node_name: Node)

@export  var min_y: float = -240
@export  var max_y: float = 240
@export var max_good: float  = 0.9
@export var min_good: float = 0.5
@export var audioplayer: AudioStreamPlayer
@export_category("Yoinker Location")
@export var stolen_wait_point: Node2D

var is_stolen: bool = false
var knob_type: String = "slider"
var dragged: bool = false
var is_active: bool = true
@export_range(0.0, 1.0) var value: float = 0.5


@onready  var Knob: Area2D = $Knob

func _ready():
	Knob.position.y = lerp(min_y, max_y, value)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			dragged = false
		
			
	if event is InputEventMouseMotion and dragged:
		if not audioplayer.playing:
			audioplayer.play()
		var mouse_y = to_local(get_global_mouse_position()).y
		Knob.position.y = clamp(mouse_y, min_y, max_y )
		
		value = inverse_lerp(min_y, max_y, Knob.position.y)
		sliderposition.emit(value)
		if is_good():
			fixed()
		else:
			broken()
		if value > 0.9 or value < 0.1:
			cranked_up.emit()
	else:
		if audioplayer.playing:
			audioplayer.stop()
func _on_knob_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if not is_active:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			dragged = true
func fixed():
	imfixed.emit(self)
func broken():
	imbroken.emit(self)
	
#getter
func get_value():
	return value

func get_knob_type():
	return knob_type
	
func get_is_knob_active():
	return is_active
	
func get_min_good():
	return min_good
func get_max_good():
	return max_good
	
#other funcs
func disable_knob():
	is_active = false
	dragged = false
func enable_knob():
	is_active = true
	dragged = false
func is_good():
	if value >= min_good and value <= max_good:
		return true
	else:
		return false
func change_value(type, amount):
	#value can be is_active, value, min_good, max_good
	if type == "is_active":
		is_active = amount
	if type == "value":
		value = clamp(amount, 0.0, 1.0)
		Knob.position.y = lerp(min_y, max_y, value)
		sliderposition.emit(value)
		if is_good():
			fixed()
		else:
			broken()
		if value > 0.9 or value < 0.1:
			cranked_up.emit()
	if type == "min_good":
		min_good = amount
	if type == "max_good":
		max_good = amount
		
		
func get_stolen_wait_point() -> Vector2:
	if stolen_wait_point:
		return stolen_wait_point.global_position
	return global_position

func steal_knob():
	if is_stolen:
		return
	is_stolen = true
	is_active = false
	$Knob.visible = false
	Knob.input_pickable = false

func return_knob():
	if not is_stolen:
		return
	is_stolen = false
	is_active = true
	$Knob.visible = true
	Knob.input_pickable = true

func get_preview_data():
	return $Knob/Sprite2D
