extends Sprite2D

@export var img1: Texture2D
@export var img2: Texture2D
@export var click_area: Area2D
@export var sfx_player: AudioStreamPlayer

var is_pressed: bool = false

func _ready() -> void:
	texture = img1
	click_area.input_event.connect(_on_area_input)

func _on_area_input(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		is_pressed = true
		texture = img2
		sfx_player.play()

func _input(event: InputEvent) -> void:
	if is_pressed and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		is_pressed = false
		texture = img1
