extends Control

signal exit
signal restart
signal next_level

func open():
	visible = true
	get_tree().paused = true

func close():
	visible = false
	get_tree().paused = false

func _on_exit_btn_pressed() -> void:
	exit.emit()


func _on_restart_btn_pressed() -> void:
	restart.emit()


func _on_next_btn_pressed() -> void:
	next_level.emit()
