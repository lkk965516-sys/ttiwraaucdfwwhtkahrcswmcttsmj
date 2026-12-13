class_name CreatureManager
extends Node2D

@export var creature_types: Array[CreatureData]
@export var manager_cooldown: float = 1.0

var day_manager
var tick_timer: float = 0.0
var spawn_timers: Dictionary = {}
@export var blocker_spot: Node2D
func _ready():
	get_viewport().physics_object_picking_sort = true
	get_viewport().physics_object_picking_first_only = true
	day_manager = get_tree().get_first_node_in_group("DayManager")
	creature_types.clear()
	var folder = "res://resources/enemies/" + ["Easy", "Medium", "Hard"][NewAutoloadScript.state] + "/"
	for file in DirAccess.get_files_at(folder):
		creature_types.append(load(folder + file.trim_suffix(".remap")))
	for data in creature_types:
		spawn_timers[data] = 0.0
	
	await get_tree().create_timer(30.0, false).timeout
	for data in creature_types:
		if data is ShifterData:
			_spawn(data)
			spawn_timers[data] = 0.0
			break

	
func _process(delta):
	for data in creature_types:
		spawn_timers[data] += delta

	tick_timer += delta
	if tick_timer >= manager_cooldown:
		tick_timer = 0.0
		_roll_creature_acts()
		_roll_spawns()
	
	
func _roll_creature_acts():
	for creature: Creature in get_tree().get_nodes_in_group("creatures"):
		if creature.can_act(randi_range(1, 20)):
			creature.act()

func _roll_spawns():
	for data in creature_types:
		if spawn_timers[data] > data.min_spawn_time:
			if data is ShifterData and day_manager != null:
				
				if _count_alive(data) < day_manager.hour:
					if data.spawn_activity >= randi_range(1, 20):
						_spawn(data)
						spawn_timers[data] = 0.0
			elif _count_alive(data) < data.max_count:
				if data.spawn_activity >= randi_range(1, 20):
					_spawn(data)
					spawn_timers[data] = 0.0

func _count_alive(data: CreatureData) -> int:
	var count = 0
	for creature: Creature in get_tree().get_nodes_in_group("creatures"):
		if creature.data == data and not creature.destroyed:
			count += 1
	return count

func _spawn(data: CreatureData):
	var creature: Creature = data.scene.instantiate()
	creature.data = data
	add_child(creature)
	if data is CoverData:
		creature.spawn(blocker_spot.position)
	else:
		creature.spawn(Vector2(0, 1000000))
		
