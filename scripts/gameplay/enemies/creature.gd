class_name Creature
extends Node2D

@export var data: CreatureData

var clicks_for_stop_current: int
var clicks_for_kill_current: int

var is_acting: bool
var destroyed: bool = false

var target_knob

signal spawned
signal removed
signal clicked
signal stopped

@export var area_2d: Area2D 
#= get_tree().get_first_node_in_group("hitbox")

func _ready():
	area_2d.input_event.connect(handle_on_click)
	
func _process(delta):
	pass

func spawn(spawn_position: Vector2):
	spawned.emit()
	clicks_for_kill_current = data.clicks_for_kill
	clicks_for_stop_current = data.clicks_for_stop
	position = spawn_position
	is_acting = false
	destroyed = false
	add_to_group("creatures")
	
	_on_spawn()
	
	
func can_act(dice_roll: int) -> bool:
#	essentially just says is it alive, can act, rolled to act well, and is their unique critera as a subclass fine
	return not is_acting and not destroyed and data.activity_level >= dice_roll and _can_act()
	
func act():
	is_acting = true
	_on_act()

# need all three inputs, as events give all three
func handle_on_click(viewport, input, shape):
	if input is InputEventMouseButton and input.pressed and input.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit()
		clicks_for_kill_current -=1
		if is_acting:
			clicks_for_stop_current -=1
		
		if clicks_for_kill_current <= 0:
			remove()
		
		elif clicks_for_stop_current <= 0:
			clicks_for_stop_current = 0
			stop()

func stop():
	stopped.emit()
	is_acting = false
	clicks_for_stop_current = data.clicks_for_stop
	_on_stopped()
	target_knob = null
	
	
func remove():
	if destroyed:
		return
		
	destroyed = true
	
#	stops mouse input
	area_2d.input_pickable = false
	
	_on_removed()
	target_knob = null
	removed.emit()
	queue_free()
	


func find_target_knob():
	var valid_knobs: Array = []
	for knob in get_tree().get_nodes_in_group("Knobs"):
		if _is_knob_available(knob):
			valid_knobs.append(knob)
	
	if valid_knobs.is_empty():
		return null
	
	return valid_knobs.pick_random()
			
#returns if know is disabled or owned by another creature
func _is_knob_available(knob) -> bool:
	if not knob.get_is_knob_active():
		return false
	for creature: Creature in get_tree().get_nodes_in_group("creatures"):
			if creature != self:
				if creature.target_knob == knob:
					return false
	
	return true

# bulding the getter as we may have to rebuild some things relating to getting values
func get_knob_value(knob):
	return knob.get_value()
#same for this
func set_knob_value(knob, value):
	knob.change_value("value", value)

func alter_target_knob():
	pass
	
func find_spawn_position():
	pass

func _on_spawn():
	pass

func _on_act():
	pass

func _on_stopped():
	pass

func _on_removed():
	pass

func _can_act() -> bool:
	return true
