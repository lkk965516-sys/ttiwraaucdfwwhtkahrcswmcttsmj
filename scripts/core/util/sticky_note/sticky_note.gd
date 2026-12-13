class_name StickyNote
extends Node2D


#signal to damage the blocker creature
signal object_removed

enum State {PLACED, CRUMPLING, HOLDING, FALLING}
var state: State = State.PLACED

@export var texture_dict: Dictionary[Texture2D, Texture2D]

@export_category("Objects")
@export var body: Node2D
@export var sprite: Sprite2D
@export var area_2d: Area2D
@export var click_sound: AudioStreamPlayer
@export var crumple_sound: AudioStreamPlayer

@export_category("Crumple")
@export_range(0.1, 5, 0.05) var hold_time: float = 0.6
@export_range(0, 30, 0.5) var shake_strength: float = 4
@export_range(0.1, 1, 0.05) var crumpled_scale: float = 0.5

@export_category("Physics")
@export var gravity: float = 1000
@export var throw_multiplier: float = 1
@export var max_speed: float = 3000



var texture: Texture2D
var hold_timer: float
var velocity: Vector2
var grab_offset: Vector2


func _ready():
	area_2d.input_event.connect(_on_input_event)
	
#	this var exists to give a key to the crumpled ver, not sure if art team will have different crumpled papers
	if not texture_dict.is_empty():
		texture = texture_dict.keys().pick_random()
		sprite.texture = texture

func _process(delta):
	if state == State.CRUMPLING:
			_process_crumpling(delta)
	elif state == State.HOLDING:
			_process_holding(delta)
	elif state == State.FALLING:
			_process_falling(delta)
			
func _process_crumpling(delta):
	hold_timer += delta
	
	if Engine.get_process_frames() % 3 == 0:
#		sets the x and y coords to a rand num between -shake and +shake
		sprite.position = Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
			)


	
	if hold_timer >= hold_time:
		_crumple()
		
func _process_holding(delta):	
	
	var target = get_global_mouse_position() + grab_offset
	var frame_velocity = (target - global_position) / delta
	velocity = velocity.lerp(frame_velocity, min(1.0, 20.0 * delta))
	global_position = target
	

func _process_falling(delta):
	velocity.y += gravity * delta
	global_position += velocity * delta
	
	if global_position.y > 2000:
		object_removed.emit()
		queue_free()
	
func _on_input_event(viewport, input, shape):
	if input is InputEventMouseButton:
		if input.pressed and input.button_index == MOUSE_BUTTON_LEFT:
			if state == State.PLACED:
				_start_shake()
			elif state == State.FALLING:
				click_sound.play()
				_start_hold()

func _input(action):
	if action is InputEventMouseButton and action.button_index == MOUSE_BUTTON_LEFT:
		if not action.pressed:
			if state == State.CRUMPLING:
				_cancel_shake()
			elif state == State.HOLDING:
				
#				thank you reddit for the line below (no clue limit_length existed)
				velocity = (velocity * throw_multiplier).limit_length(max_speed)

				state = State.FALLING
				
func _start_shake():
	state = State.CRUMPLING
	hold_timer = 0
	click_sound.play()
	crumple_sound.play()
	
func _cancel_shake():
	state = State.PLACED
	sprite.position = Vector2.ZERO
	crumple_sound.stop()
	
func _crumple():
	reparent(get_parent().get_parent())
	z_index = 999
	sprite.position = Vector2.ZERO
	sprite.texture = texture_dict[texture]
	body.scale = Vector2.ONE * crumpled_scale
	_start_hold()
	
func _start_hold():
	grab_offset = global_position - get_global_mouse_position()
	state = State.HOLDING
	velocity = Vector2.ZERO
	

	
