class_name Yoink
extends  Creature
@export var sprite : AnimatedSprite2D
enum State {NONE, ENTERING, LEAVING, GRABBING,}
var state: State = State.NONE

var flee_timer: float = 0.0
var flee_cooldown: float = 0.5
 
var camera: Camera2D    
@export var sfx: AudioStreamPlayer
var cursor_near: bool
var has_stolen_knob: bool
var is_escaping: bool
var grab_timer: float
var escape_direction: Vector2
var flee_direction: Vector2

var yoink_data: YoinkData

func _ready():
	super()
	camera = get_tree().get_first_node_in_group("MainCamera")

	area_2d.input_event.disconnect(handle_on_click)
	area_2d.mouse_entered.connect(func(): cursor_near = true)
	area_2d.mouse_exited.connect(func(): cursor_near = false)



func _process(delta):
	flee_timer += delta
	match state:
		State.ENTERING:
			_process_entering(delta)
		State.GRABBING:
			_process_grabbing(delta)
		State.LEAVING:
			_process_leaving(delta)

func _process_entering(delta):
	global_position = global_position.move_toward(target_knob.global_position, yoink_data.walk_speed * delta)
	if global_position.is_equal_approx(target_knob.global_position):
		_start_grab()
		
	
func _process_grabbing(delta):
	pass
	
func _process_leaving(delta):
	var cam_size = get_viewport_rect().size / camera.zoom
	var cam_centre = camera.global_position + camera.offset
	var screen = Rect2(cam_centre - cam_size / 2, cam_size)
	
	if is_escaping:
		global_position += escape_direction * yoink_data.flee_speed * delta
		if not screen.grow(yoink_data.edge_overshoot).has_point(global_position):
			stop()
		return
	var op_dir
	if cursor_near:
		flee_timer = 0
		op_dir = (global_position - get_global_mouse_position()).normalized()
		flee_direction = op_dir
		global_position += op_dir * yoink_data.flee_speed * delta
		if not screen.has_point(global_position):
			is_escaping = true
			escape_direction = op_dir
	
	else:
		if flee_timer < flee_cooldown:
			global_position += flee_direction * yoink_data.flee_speed * delta
		var stand_point = target_knob.get_stolen_wait_point()
		global_position = global_position.move_toward(stand_point, yoink_data.walk_speed * delta)
	
func _on_spawn():
	yoink_data = data as YoinkData
	state = State.NONE
	target_knob = null
	has_stolen_knob = false
	is_escaping = false
	cursor_near = false
	sprite.play("default")

func _can_act() -> bool:
	if state == State.NONE and find_target_knob() != null:
		return true
	else:
		return false
	
func _on_act():
	target_knob = find_target_knob()
	if target_knob == null:
		is_acting = false
		return
	
	is_escaping = false
	cursor_near = false
	grab_timer = 0
	has_stolen_knob = false

	global_position = find_edge(target_knob.global_position)
	state = State.ENTERING
	sprite.play("default")
	
	
func _start_grab():
	sfx.play()
	state = State.GRABBING
	if target_knob.get_knob_type() == "button":
		target_knob.change_value("good_state", false)
	grab_timer = 0
	has_stolen_knob = true
	
	sprite.play("eating")
	await sprite.animation_finished
	steal_knob(target_knob)
	if state != State.GRABBING: # got stopped/removed while eating
		return
	state = State.LEAVING

func _on_stopped():
	_return_knob()
	state = State.NONE
	is_escaping = false
	cursor_near = false
	grab_timer = 0
	escape_direction = Vector2.ZERO
	sprite.play("default")

func _on_removed():
	_return_knob()

func _return_knob():
	if target_knob != null:
		if has_stolen_knob:
			return_knob(target_knob)
			has_stolen_knob = false
			
	
func steal_knob(knob):
	knob.steal_knob()
#	add a funk to knobs to do easily
	
func return_knob(knob):
	knob.return_knob()
	remove()
#	add a funk to knobs to do easily

func find_edge(point: Vector2) -> Vector2:
	var cam_size = get_viewport_rect().size / camera.zoom
	var cam_centre = camera.global_position + camera.offset
	var viewport_size = Rect2(cam_centre - cam_size / 2, cam_size)
	
	
	var dist_to_left = point.x - viewport_size.position.x
	var dist_to_right = viewport_size.end.x - point.x
	var dist_to_bottom = viewport_size.end.y - point.y
	
	
	var nearest_side = min(dist_to_left, dist_to_bottom, dist_to_right)
	
	
	if nearest_side == dist_to_left:
		return Vector2(viewport_size.position.x - viewport_size.size.x * 0.3, point.y)
	elif nearest_side == dist_to_right:
		return Vector2(viewport_size.end.x + viewport_size.size.x * 0.3, point.y)
	else:
		return Vector2(point.x, viewport_size.end.y + viewport_size.size.y * 0.3)
