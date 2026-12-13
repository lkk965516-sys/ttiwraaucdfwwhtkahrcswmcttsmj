extends Label


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var core = get_tree().get_first_node_in_group("Core")
	core.health_changed.connect(on_health_changed)

func on_health_changed(health):
	text = str(int(health))
