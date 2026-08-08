extends Node

@onready var hud: CanvasLayer = $HUD
@onready var pause_button: TextureButton = $HUD/PauseButton
@onready var pause_menu: Control = $PauseMenu
@onready var level_select_screen: Control = $LevelSelect
@onready var level_completed_screen: Control = $LevelCompleted
@onready var level_failed_screen: Control = $LevelFailed
@onready var current_level_container: Node2D = $CurrentLevelContainer

func _ready() -> void:
	LevelManager.current_level_container = current_level_container
	level_select_screen.show()
	hud.hide()
	LevelManager.level_loaded.connect(_on_level_loaded)
	LevelManager.level_failed.connect(_on_level_failed)
	LevelManager.level_completed.connect(_on_level_completed)
	
	pause_button.pause.connect(_on_pause_clicked)
	pause_menu.resume.connect(_on_resume_clicked)
	pause_menu.restart.connect(_on_restart_clicked)
	pause_menu.exit.connect(_on_exit_clicked)
	level_failed_screen.exit.connect(_on_exit_clicked)
	level_failed_screen.restart.connect(_on_restart_clicked)
	level_completed_screen.exit.connect(_on_exit_clicked)
	level_completed_screen.restart.connect(_on_restart_clicked)
	level_completed_screen.next_level.connect(_on_next_level_clicked)
	

func _on_level_loaded():
	hud.show()

func _on_pause_clicked():
	if pause_menu.visible:
		pause_menu.close()
	else:
		pause_menu.open()

func _on_resume_clicked():
	pause_menu.close()


func _on_restart_clicked():
	pause_menu.close()
	level_failed_screen.close()
	level_completed_screen.close()
	LevelManager.restart_level()


func _on_exit_clicked():
	pause_menu.close()
	level_failed_screen.close()
	level_completed_screen.close()
	hud.hide()
	level_select_screen.show()
	LevelManager.unload_level()

func _on_level_failed():
	get_tree().paused = true
	level_failed_screen.show()

func _on_level_completed():
	level_completed_screen.open()
	var level_num = GameManager.current_level_num
	var stars = LevelManager.stars_collected
	
	GameManager.save_level_stars(level_num, stars)

func _on_next_level_clicked():
	level_completed_screen.close()
	LevelManager.load_next_level()
