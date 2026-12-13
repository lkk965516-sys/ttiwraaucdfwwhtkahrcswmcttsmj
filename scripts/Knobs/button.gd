extends Area2D
signal buttonstate(is_pressed: bool)
signal cranked_up
signal imfixed(node_name: Node)
signal imbroken(node_name: Node)

@export var max_good: float 
@export var min_good: float #we can ignore that for the button because we use good_state
@export var audioplayer: AudioStreamPlayer
@export_category("Yoinker Location")
@export var stolen_wait_point: Node2D
@onready var ReleasedSprite = $SpriteReleased
@onready var PressedSprite = $SpritePressed

var is_stolen: bool = false
var is_pressed: bool = false
var is_active: bool = true
var knob_type: String = "button"
@export var good_state: bool = false

func _ready() -> void:
	update_sprite()

func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if not is_active:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and not is_pressed:
				audioplayer.play()
				is_pressed = true
				update_sprite()
				if not good_state:
					good_state = true
					fixed()
				buttonstate.emit(is_pressed)
				if is_pressed == true:
					cranked_up.emit()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			if is_pressed:
				is_pressed = false
				update_sprite()
				#buttonstate.emit(is_pressed)   only if you wanna track if the button was realeased
				
func update_sprite():
	PressedSprite.visible = is_pressed
	ReleasedSprite.visible != is_pressed
	
func fixed():
	imfixed.emit(self)
func broken():
	imbroken.emit(self)
	
func is_good():
	return good_state
#getter
func get_value():
	return is_pressed

func get_knob_type():
	return knob_type
	
func get_is_knob_active():
	return is_active
	
func get_min_good():
	return min_good
func get_max_good():
	return max_good
func imitate_click():
	if not is_active:
		return
	is_pressed = true
	buttonstate.emit(is_pressed)
	if is_good():
		fixed()
	cranked_up.emit()
	await get_tree().create_timer(0.1).timeout
	is_pressed = false
	update_sprite()
	
#other funcs
func disable_knob():
	is_active = false
func enable_knob():
	is_active = true
func change_value(type, amount):
	#value can be is_active, min_good, max_good
	if type == "value":
		var new_state := bool(amount)
		
		if new_state != is_pressed:
			is_pressed = new_state
			buttonstate.emit(is_pressed)
	if type == "good_state":
		var was_good := good_state
		good_state = bool(amount)
		if was_good and not good_state:
			broken()
	if type == "is_active":
		is_active = amount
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
	$SpritePressed.visible = false
	$SpriteReleased.visible = false
	input_pickable = false


func return_knob():
	if not is_stolen:
		return
	is_stolen = false
	is_active = true
	$SpritePressed.visible = false
	$SpriteReleased.visible = true
	input_pickable = true

func get_preview_data():
	return $SpriteReleased
