extends VBoxContainer

var owner_knob: Node
var solved : bool = false
var started : bool = false

@onready var description = $Label
@onready var timer =  $Timer
@onready var countdown = $Countdown
@onready var viewport = $PanelContainer/SubViewportContainer/SubViewport

func setup(knob: Node):
	
	owner_knob = knob
	description.text = "Fix " + knob.name
	$Countdown.visible = false
	$PanelContainer/SubViewportContainer.visible = false
	
	$PanelContainer/SubViewportContainer/SubViewport/KnobPreview.update_preview(knob)
func check_solved():
	return solved

func start():
	if started:
		return
	$Countdown.visible = true
	$PanelContainer/SubViewportContainer.visible = true
	started = true
	timer.start(randi() % 5 + 15 )
	
func _process(delta: float) -> void:
	if timer.time_left > 0:
		countdown.text = str(int(ceil(timer.time_left)))
