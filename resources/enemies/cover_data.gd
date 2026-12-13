class_name CoverData
extends CreatureData

@export_group("Cover")
@export var note_scene: PackedScene
@export_range(1, 200, 1) var max_notes: int = 50
@export_range(0, 500, 1) var screen_margin: float = 80.0
