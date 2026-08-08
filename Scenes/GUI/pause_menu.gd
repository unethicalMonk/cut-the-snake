extends Control

signal resume
signal restart
signal exit

func open():
	visible = true
	get_tree().paused = true

func close():
	visible = false
	get_tree().paused = false

func _on_resume_btn_pressed() -> void:
	resume.emit()

func _on_restart_btn_pressed() -> void:
	restart.emit()

func _on_exit_btn_pressed() -> void:
	exit.emit()
