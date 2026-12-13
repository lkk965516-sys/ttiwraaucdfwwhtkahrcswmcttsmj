extends Node2D
signal health_changed(current_hp: float)
signal died

@export var max_hp:float = 100.0
@export var speed: float = 90

var current_hp: float 
var is_dead: bool = false

@export var boom: AudioStreamPlayer
@export var beep: AudioStreamPlayer
@export var healthy: Node3D
@export var damaged: Node3D
@export var critical: Node3D

@export var Standhealthy: Node3D
@export var Standdamaged: Node3D
@export var Standcritical: Node3D

@export var pulse_speed: float = 4
@export var min_energy: float = 0.0
@export var max_energy: float = 1.0

@export var corematerial: StandardMaterial3D
var time: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_viewport().physics_object_picking_sort = true
	get_viewport().physics_object_picking_first_only = true
	current_hp = max_hp
	update_visuals()

func take_damage(amount: float):
	if is_dead or amount <= 0:
		return
	current_hp = maxf(current_hp - amount, 0) #hp cant go under 0
	health_changed.emit(current_hp)
	update_visuals()
	update_sounds()
	if current_hp == 0:
		is_dead = true
		died.emit()

func update_visuals():
	healthy.visible = false
	damaged.visible = false
	critical.visible = false
	Standhealthy.visible = false
	Standdamaged.visible = false
	Standcritical.visible = false
	
	if current_hp > 50:
		healthy.visible = true
		Standhealthy.visible = true
	
	elif current_hp > 25:
		damaged.visible = true
		Standdamaged.visible = true
	
	elif current_hp > 0:
		critical.visible = true
		Standcritical.visible = true

func _process(delta: float) -> void:
	for core in $SubViewportContainer/SubViewport/HealthModels.get_children():
		core.rotation.y += deg_to_rad(speed) * delta
	time += delta
	var sine = (sin(time * pulse_speed) + 1.0) / 2.0
	corematerial.emission_energy_multiplier = lerp(min_energy, max_energy, sine)

func update_sounds():
	beep.play()
	await get_tree().create_timer(1.0).timeout
	shake_camera()
	boom.play()
	
func shake_camera():
	var camera := get_viewport().get_camera_2d()
	print("shake, camera = ", camera)
	var tween = create_tween()
	for i in 16:
		tween.tween_property(camera, "offset", Vector2(randf_range(-23, 23), randf_range(-23, 23)), 0.03)
	tween.tween_property(camera, "offset", Vector2.ZERO, 0.03)
