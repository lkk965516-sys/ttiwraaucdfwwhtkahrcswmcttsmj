class_name Shifter
extends Creature

var shifter_data: ShifterData
@export var sfx: AudioStreamPlayer
func _ready():
	pass
	
func _process(_delta):
	pass

func spawn(_spawn_position: Vector2):
	clicks_for_kill_current = data.clicks_for_kill
	clicks_for_stop_current = data.clicks_for_stop
	is_acting = false
	destroyed = false
	add_to_group("creatures")
	shifter_data = data as ShifterData
	visible = false
	sfx.play()

func remove():
	pass

func _can_act() -> bool:
	return find_target_knob() != null

func _on_act():
	target_knob = find_target_knob()
	if target_knob == null:
		is_acting = false
		return

	_shift_good_range(target_knob)
	stop()

func _shift_good_range(knob) -> void:
	var type = knob.get_knob_type()
	if type == "switch":
		_shift_bool(knob, "good_value", knob.get_value())
	elif type == "button":
		knob.change_value("good_state", false)
	else:
		_shift_range(knob, type)
	
func _shift_bool(knob, key: String, current: bool) -> void:
	var new_good: bool = (not current) if shifter_data.force_break else randf() < 0.5
	knob.change_value(key, new_good)


func _shift_range(knob, type: String) -> void:
	var lo: float = knob.get_min_good()
	var hi: float = knob.get_max_good()
	var half_width := (hi - lo) / 2.0
	var old_centre := (lo + hi) / 2.0
	var value: float = get_knob_value(knob)

	var c_min := half_width
	var c_max := 1.0 - half_width
	var new_centre := c_max if old_centre < 0.5 else c_min 

	for i in 12:
		var candidate := randf_range(c_min, c_max)
		if absf(candidate - old_centre) < shifter_data.min_shift:
			continue
		if shifter_data.force_break \
				and value >= candidate - half_width \
				and value <= candidate + half_width:
			continue
		new_centre = candidate
		break

	knob.change_value("min_good", new_centre - half_width)
	knob.change_value("max_good", new_centre + half_width)

	if type == "knob":
		knob.rotate_knob(0)
	elif type == "slider":
		knob.change_value("value", knob.get_value())
