extends TextureButton

signal pause()

func _on_pressed() -> void:
	pause.emit()
