class_name Cover
extends Creature

enum State {NONE, SPAWNING_NOTES, LEAVING}
var state: State = State.NONE

@export var sprite: AnimatedSprite2D

var player_cam: Camera2D
var notes: Array = []

var cover_data: CoverData

func _ready():
	super()
	player_cam = get_tree().get_first_node_in_group("PlayerCam")
	area_2d.input_event.disconnect(handle_on_click)
	
	
func _on_spawn():
	cover_data = data as CoverData
	notes.clear()
	state = State.SPAWNING_NOTES
	sprite.play("enter")
	await sprite.animation_finished
	if state != State.LEAVING:
		sprite.play("idle")
	
func _can_act() -> bool:
	if state == State.SPAWNING_NOTES and notes.size() < cover_data.max_notes:
		return true
	else :
		return false
	
func _on_act():
	_spawn_note()
	is_acting = false
	
func _spawn_note():
	var cam_size = get_viewport_rect().size / player_cam.zoom
	var cam_centre = player_cam.global_position + player_cam.offset
	var screen = Rect2(cam_centre - cam_size / 2, cam_size).grow(-cover_data.screen_margin)
	
	var note = cover_data.note_scene.instantiate()
	player_cam.add_child(note)
	note.global_position = Vector2( randf_range(screen.position.x, screen.end.x), randf_range(screen.position.y, screen.end.y))
	
	note.object_removed.connect(_on_note_removed.bind(note))
	notes.append(note)	
		
func _on_note_removed(note):
	notes.erase(note)
	if state != State.SPAWNING_NOTES:
		return
	
	clicks_for_kill_current -= 1
	if clicks_for_kill_current <= 0:
		_leave()
		
func _leave():
	state = State.LEAVING
	sprite.play("leave")
	await sprite.animation_finished
	remove()	
	
	
	
	
	
	
	
