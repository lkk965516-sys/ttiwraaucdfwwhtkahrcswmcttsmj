extends HSlider

@onready var master_bus_index: int = AudioServer.get_bus_index("Master")

func _ready() -> void:

	min_value = 0.0
	max_value = 1.0
	step = 0.01 
	
	var current_db: float = AudioServer.get_bus_volume_db(master_bus_index)
	value = db_to_linear(current_db)
	
	value_changed.connect(_on_value_changed)

func _on_value_changed(new_value: float) -> void:
	AudioServer.set_bus_volume_db(master_bus_index, linear_to_db(new_value))
	
	AudioServer.set_bus_mute(master_bus_index, new_value <= 0.0)
