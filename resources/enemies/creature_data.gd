class_name CreatureData
extends Resource

@export var scene: PackedScene

@export_group("Clicks")
@export_range(1, 99, 1) var clicks_for_stop: int = 1
@export_range(1, 99, 1) var clicks_for_kill: int = 1

@export_group("Behaviour")
@export_range(0, 20, 1) var activity_level: int = 1

@export_group("Spawning")
@export_range(0, 50, 1) var max_count: int = 1
@export_range(1, 30, 0.1) var default_spawn_time: float
@export_range(-1, 1, 0.05, "or_greater") var spawn_activity: float
@export_range(1, 30, 0.1) var min_spawn_time: float
