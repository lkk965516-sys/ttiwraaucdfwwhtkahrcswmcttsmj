class_name Fidgit
extends  Creature

enum State {NONE, APPROACHING, TURNING, RETRACTING}
var state: State = State.NONE

#THE DESK CAM NEEDS TO BE THIS ONE
#I WILL FORGET LETS HOPE I DONT
#THIRD LINE SO ITS EASIER TO SEE, check ready
var camera: Camera2D
#1 or 0
var turn_direction: int
@export var click_sfx: AudioStreamPlayer
var click_tween: Tween
var sprite_base_scale: Vector2
var turn_timer: float
var flip_timer: float
var has_locked_knob: bool
var edge: Vector2
var tween: Tween

var fidgit_data: FidgitData

@export var variants: Array[SpriteFrames]   # drag the 3 .tres files in here in the Inspector

var sprite: AnimatedSprite2D

func _ready():
	super()
	camera = get_tree().get_first_node_in_group("MainCamera")
	sprite = area_2d.get_node("AnimatedSprite2D")
	sprite_base_scale = sprite.scale
	clicked.connect(_on_clicked)

func _process(delta):
	if state == State.TURNING:
		_turn_knob(delta)



func remove():
	if destroyed:
		return
		
	destroyed = true
	is_acting = false
	_disable_area2d()
	_kill_tween()
	
	if target_knob != null and has_locked_knob:
		if target_knob.has_signal("cranked_up") and target_knob.cranked_up.is_connected(_on_knob_cranked):
			target_knob.cranked_up.disconnect(_on_knob_cranked)
		target_knob.enable_knob()
		has_locked_knob = false
		
	target_knob = null
	
	# If it's already off-screen, delete immediately; otherwise retract first
	if state == State.NONE:
		removed.emit()
		queue_free()
	else:
		_end_reach()
		

func _on_spawn():
	fidgit_data = data as FidgitData
	state = State.NONE
	target_knob = null
	has_locked_knob = false
	_disable_area2d()
	
	sprite.sprite_frames = variants.pick_random()
	sprite.animation = "twist"
	sprite.stop()
	sprite.frame = 0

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
	
	edge = find_edge(target_knob.global_position)
	turn_direction = _find_direction_for_turn()
	
	turn_timer = 0
	flip_timer = 0
	_start_reach()

func _on_clicked():
	if click_sfx:
		click_sfx.play()
	if click_tween:
		click_tween.kill()
	sprite.scale = sprite_base_scale
	click_tween = create_tween()
	click_tween.tween_property(sprite, "scale", sprite_base_scale * 0.8, 0.05)
	click_tween.tween_property(sprite, "scale", sprite_base_scale, 0.1)
		
func find_edge(point: Vector2) -> Vector2:
#
	var cam_size = get_viewport_rect().size / camera.zoom
	var cam_centre = camera.global_position + camera.offset
	var viewport_size = Rect2(cam_centre - cam_size / 2, cam_size)
#	---
	var dist_to_left = point.x	- viewport_size.position.x
	var dist_to_right = viewport_size.end.x - point.x
	var dist_to_bottom = viewport_size.end.y - point.y
	
	var nearest_side = min(dist_to_left,dist_to_bottom,dist_to_right)
	
	if nearest_side == dist_to_left:
		return Vector2(viewport_size.position.x - viewport_size.size.x * 0.3, point.y)
	elif nearest_side == dist_to_right:
		return Vector2(viewport_size.end.x + viewport_size.size.x * 0.3, point.y)         # CHANGED: starts from the right edge, plus 30% of the width
	else :
		return Vector2(point.x, viewport_size.end.y + viewport_size.size.y * 0.3)
func _turn_knob(delta):
	turn_timer += delta
	var type = target_knob.get_knob_type()
	if type == "switch" or type == "button":
		flip_timer += delta
		if flip_timer > fidgit_data.flip_interval:
			flip_timer = 0
			if type == "switch":
				set_knob_value(target_knob, not get_knob_value(target_knob))
			else:
				target_knob.change_value("good_state", false)
	else:
		var val = get_knob_value(target_knob)
		set_knob_value(target_knob, val + turn_direction * fidgit_data.change_rate * delta)
	
	if turn_timer >= fidgit_data.change_duration:
		stop()
		
func _on_knob_cranked():
	if state == State.TURNING:
		stop()

func _on_stopped():
	_kill_tween()
	
	if target_knob != null and has_locked_knob:
		if target_knob.has_signal("cranked_up") and target_knob.cranked_up.is_connected(_on_knob_cranked):
			target_knob.cranked_up.disconnect(_on_knob_cranked)
		target_knob.enable_knob()
		has_locked_knob = false
		
	_end_reach()
	
func _on_removed():
	_kill_tween()
	if target_knob != null and has_locked_knob:
		if target_knob.has_signal("cranked_up") and target_knob.cranked_up.is_connected(_on_knob_cranked):
			target_knob.cranked_up.disconnect(_on_knob_cranked)
		target_knob.enable_knob()
		has_locked_knob = false
	_end_reach()
func _start_reach():
	state = State.APPROACHING
	area_2d.global_position = edge
	area_2d.rotation = (target_knob.global_position - edge).angle() + deg_to_rad(90)
	_enable_area2d()
	
	tween = create_tween()
	tween.tween_property(area_2d, "global_position", target_knob.global_position, edge.distance_to(target_knob.global_position) / fidgit_data.speed_reach)
	tween.tween_callback(_start_turn)

	
func _end_reach():
	state = State. RETRACTING
	tween = create_tween()
	tween.tween_property(area_2d, "global_position", edge, area_2d.global_position.distance_to(edge) / fidgit_data.speed_reach * 0.2)
	tween.tween_callback(_retract_finish)
	
	sprite.stop()
	sprite.frame = 0


func _retract_finish():
	state = State.NONE
	_disable_area2d()
	
	
func _start_turn():
	state = State.TURNING
	sprite.play("twist")
	target_knob.disable_knob()
	has_locked_knob = true
	var type = target_knob.get_knob_type()

	if type == "knob" or type == "slider":
		target_knob.cranked_up.connect(_on_knob_cranked)
		
			
#0 is lower 1 is higher
func _find_direction_for_turn() -> int:
	var type = target_knob.get_knob_type()
	if type == "switch" or type == "button":
		return 1   # unused for flips, but might be later
	
	var min = target_knob.get_min_good()
	var max = target_knob.get_max_good()
	
	var centre = (min + max) / 2
	
	if is_equal_approx(get_knob_value(target_knob), centre):
		if centre > 0.5:
			return -1
		else:
			return 1
	
	if get_knob_value(target_knob) < centre:
		return -1
	else:
		return 1
	
	
	
func _disable_area2d():
	area_2d.input_pickable = false

func _enable_area2d():
	area_2d.input_pickable = true

func _kill_tween():
	if tween:
		tween.kill()
