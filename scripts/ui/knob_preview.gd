extends Node2D

func update_preview(knob: Node):
	var source = knob.get_preview_data()
	
	$Sprite2D.texture = source.texture
	$Sprite2D.rotation = source.rotation
	$Sprite2D.scale = source.scale
	$Sprite2D.centered = source.centered
