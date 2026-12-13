extends Node2D

const TodolistLabel = preload("res://scenes/main/TopScreen/TodolistLabel.tscn")

var knobs
@export var sfx: AudioStreamPlayer
@onready var TodoContainer1 = $Screen2/MarginContainer/Control/TodoContainer1
@onready var TodoContainer2 = $Screen1/MarginContainer/Control/TodoContainer2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Screen1.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	$Screen2.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	knobs = get_tree().get_nodes_in_group("knobsiknobs")
	for knob in knobs:
		knob.imfixed.connect(_on_knob_fixed)
		knob.imbroken.connect(_on_knob_broken)
	refresh_todolist()

func refresh_todolist():
	for knob in knobs:
		print(knob.name, " value: ", knob.get_value(), " min: ", knob.get_min_good(), " max: ", knob.get_max_good(), " good: ", knob.is_good())
		if not knob.is_good() and not has_todo(knob):
			add_todo(knob)
	
func add_todo(knob: Node):
	var todo = TodolistLabel.instantiate()
	TodoContainer2.add_child(todo)
	todo.setup(knob)
	
func has_todo(knob: Node) -> bool:
	for container in [TodoContainer1,TodoContainer2]:
		for todo in container.get_children():
			if todo.owner_knob == knob:
				return true
	return false


func find_todo(knob: Node):
	for container in [TodoContainer1, TodoContainer2]:
		for todo in container.get_children():
			if todo.owner_knob == knob:
				return todo
	return null

func _on_knob_fixed(knob: Node):
	var todo = find_todo(knob)
	if todo:
		if todo.get_parent() == TodoContainer1 and not todo.solved:
			sfx.play()
		todo.solved = true

func _on_knob_broken(knob: Node):
	var todo = find_todo(knob)
	if todo:
		todo.solved = false
	else:
		add_todo(knob)

func _process(delta: float) -> void:
	process_todolist()

func process_todolist():
	update_todolist()
	if TodoContainer1.get_child_count() < 0.1:
		return
	var current_todo = TodoContainer1.get_child(0)
	
	if not current_todo.started:
		current_todo.start()
		
	if current_todo.solved:
		current_todo.queue_free()
		return
		
	if current_todo.timer.time_left <= 0:
		current_todo.queue_free()
		current_todo.started = false
		var core = get_tree().get_first_node_in_group("Core")
		core.take_damage(25)
		return

func update_todolist():
	if TodoContainer1.get_child_count() == 0:
		if TodoContainer2.get_child_count() == 0:
			return
		var next = TodoContainer2.get_child(0)
		TodoContainer2.remove_child(next)
		TodoContainer1.add_child(next)
