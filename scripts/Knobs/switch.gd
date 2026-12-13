extends Area2D
signal switchstate(is_on: bool)
signal cranked_up
signal imfixed(node_name: Node)
signal imbroken(node_name: Node)

@export var max_good: float  #we dont need them like in the button. we have good_value
@export var min_good: float 
@export var good_value: bool = true
@export var audioplayer: AudioStreamPlayer
@export_category("Yoinker Location")
@export var stolen_wait_point: Node2D

var is_stolen: bool = false
@export var is_on: bool = false  
var is_active: bool = true
var knob_type: String = "switch"

@onready var sprite: Sprite2D = $Sprite2D

@onready var OffSprite = $OffSprite
@onready var OnSprite = $OnSprite


func _ready():
	update_sprite(is_on)

func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if not is_active:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				is_on = not is_on
				switchstate.emit(is_on)
				audioplayer.play()
				update_sprite(is_on)
				if is_good():
					fixed()
				else:
					broken()
				if is_on:
					cranked_up.emit()

func update_sprite(is_on: bool):
	OnSprite.visible = is_on


func fixed():
	imfixed.emit(self)
func broken():
	imbroken.emit(self)
	
#getter
func get_value():
	return is_on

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
	
	return is_on == good_value
func change_value(type, amount):
	#value can be is_active, value, good_value, min_good, max_good
	if type == "is_active":
		is_active = amount
	if type == "value":
		is_on = amount
		update_sprite(is_on)
		switchstate.emit(is_on)
		if is_good():
			fixed()
		else:
			broken()
		
	if type == "min_good":
		min_good = amount
	if type == "max_good":
		max_good = amount
	elif type == "good_value":
		good_value = !good_value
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
	$OffSprite.visible = false
	$OnSprite.visible = false
	input_pickable = false

func return_knob():
	if not is_stolen:
		return
	is_stolen = false
	is_active = true
	$OffSprite.visible = true
	$OnSprite.visible = true
	input_pickable = true

func get_preview_data():
	if is_on:
		return $OnSprite
	else:
		return $OffSprite
