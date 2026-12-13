class_name YoinkData
extends CreatureData

@export_group("Yoink")
@export_range(1, 60 , 1) var time_between_movement: float = 10
@export_range(0, 1 , 0.01) var good_outcome_chance: float = 0.5

@export_group("Movement_Yoink")
@export_range(1, 1000, 1, ) var walk_speed: float = 150
@export_range(1, 2000, 1, ) var flee_speed: float = 300
@export_range(1, 1000, 1, ) var edge_overshoot: float = 100
@export_range(0, 5, 0.1) var grab_time: float = 0.5
