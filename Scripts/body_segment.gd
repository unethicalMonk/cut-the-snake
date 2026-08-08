extends Area2D

var owner_snake = null

signal segment_clicked(segment)

func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			segment_clicked.emit(self)
