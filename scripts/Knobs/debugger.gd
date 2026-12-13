extends VBoxContainer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for control in get_parent().get_children():#
		if control.is_in_group("Knobs"):
			add_debug_label(control)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func add_debug_label(control):
	var label = Label.new()
	label.text = control.name + ": null "
	#control.is_active = false
	add_child(label)
	
	if control.has_signal("buttonstate"):
		control.buttonstate.connect(func(value): label.text = control.name + ": " + str(value))
	elif control.has_signal("sliderposition"):
		control.sliderposition.connect(func(value): label.text = control.name + ": " + str(value))
	elif control.has_signal("knobrotation"):
		control.knobrotation.connect(func(value): label.text = control.name + ": " + str(value))
	elif control.has_signal("switchstate"):
		control.switchstate.connect(func(value): label.text = control.name + ": " + str(value))
		
