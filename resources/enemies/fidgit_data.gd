class_name FidgitData
extends CreatureData

@export_group("Fidgit")
@export_range(0, 1 ,0.01) var change_rate: float = 0.1
@export_range(1, 60 , 1) var change_duration: float = 10
@export_range(0.1, 10, 0.1) var flip_interval: float = 1.0
@export_range(1,1000,1) var speed_reach: int = 20
