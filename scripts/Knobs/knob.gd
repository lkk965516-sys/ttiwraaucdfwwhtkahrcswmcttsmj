extends Area2D
signal knobrotation(value: float)
signal cranked_up
signal imfixed(node_name: Node)
signal imbroken(node_name: Node)

@export var rotation_step: float = 10
@export var min_rotation: float  = -150
@export var max_rotation: float = 150
@export var max_good: float = 0.5
@export var min_good: float = 0.1
@export var audioplayer: AudioStreamPlayer

@export_category("Yoinker Location")
@export var stolen_wait_point: Node2D
@export_range(0.0, 1.0) var start_value: float = 0.5
var is_stolen: bool = false
var is_hovered: bool = false
var is_active: bool = true
var knob_type: String = "knob"

func _ready() -> void:
	change_value("value", start_value)
	if start_value < min_good or start_value > max_good:
		broken()
	else:
		fixed()


func rotate_knob(amount: float):
	rotation_degrees = clamp(rotation_degrees + amount, min_rotation, max_rotation)
	var normalized_rotation = inverse_lerp(min_rotation, max_rotation, rotation_degrees)
	knobrotation.emit(normalized_rotation)
	if normalized_rotation > min_good and normalized_rotation < max_good:
		fixed()
	else:
		broken()
	if normalized_rotation > 0.9 or normalized_rotation < 0.1:
		cranked_up.emit()


func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if not is_active:
		if audioplayer.playing:
			audioplayer.stop()
		return
		
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_LEFT:
			rotate_knob(rotation_step)
			if not audioplayer.playing:
				audioplayer.play()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN or event.button_index == MOUSE_BUTTON_MASK_RIGHT:
			rotate_knob(-rotation_step)
			if not audioplayer.playing:
				audioplayer.play()
		
		
			
	
func fixed():
	imfixed.emit(self)
func broken():
	imbroken.emit(self)
	
#getter
func get_value():
	var normalized_rotation = inverse_lerp(min_rotation, max_rotation, rotation_degrees)
	return normalized_rotation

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
func enable_knob():
	is_active = true
func is_good():
	var value = get_value()
	if value >= min_good and value <= max_good:
		return true
	else:
		return false

func change_value(type, amount):
	#value can be is_active, value, min_good, max_good
	if type == "is_active":
		is_active = amount
	if type == "value":
		var rotation = lerp(min_rotation, max_rotation, amount)
		rotation_degrees = clamp(rotation, min_rotation, max_rotation)
		knobrotation.emit(amount)
		if amount > 0.9 or amount < 0.1:
			cranked_up.emit()
	if type == "min_good":
		min_good = amount
	if type == "max_good":
		max_good = amount
	if type != "is_active":
		if is_good():
			fixed()
		else:
			broken()
		
	


func get_stolen_wait_point() -> Vector2:
	if stolen_wait_point:
		return stolen_wait_point.global_position
	return global_position

func steal_knob():
	if is_stolen:
		return
	is_stolen = true
	is_active = false
	$Dial.visible = false
	input_pickable = false

func return_knob():
	if not is_stolen:
		return
	is_stolen = false
	is_active = true
	$Dial.visible = true
	input_pickable = true

func get_preview_data():
	return $Dial
