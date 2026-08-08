extends Node

signal stars_changed(new_count)
signal level_loaded
signal level_failed
signal level_completed

var stars_collected := 0
var player_snakes : Array = []
var selected_snake = null
var current_level: Node2D = null
var current_level_container: Node2D = null

func _ready() -> void:
	reset_level_data()

func initialize_level():
	player_snakes.clear()
	player_snakes = get_tree().get_nodes_in_group("player_snakes")
	
	if player_snakes.size() > 0:
		select_snake(player_snakes[0])
	
	var exit_box = current_level.get_node("ExitBox")
	exit_box.player_snake_exited.connect(_on_player_snake_exited)

func select_snake(new_snake):
	if selected_snake == new_snake:
		return
		
	if selected_snake:
		selected_snake.is_selected = false
	
	new_snake.is_selected = true
	selected_snake = new_snake

func restart_level():
	load_level(GameManager.current_level_num)

func unload_level():
	if current_level:
		current_level.queue_free()
		current_level = null
	
	GameManager.current_level_num = 0
	GameManager.current_level_path = ""
	selected_snake = null
	stars_collected = 0

func load_level(level_num : int):
	unload_level()
	
	var level_path := ("res://Levels/level_%d.tscn" % level_num)
	
	if !FileAccess.file_exists(level_path): return
	
	GameManager.current_level_num = level_num
	GameManager.current_level_path = level_path
	
	reset_level_data()
	var level_scene := load(level_path)
	current_level = level_scene.instantiate()
	current_level_container.add_child(current_level)
	initialize_level()
	level_loaded.emit()

func load_next_level():
	load_level(GameManager.current_level_num+1)

func collect_star():
	stars_collected += 1
	stars_changed.emit(stars_collected)

func reset_level_data():
	stars_collected = 0
	stars_changed.emit(stars_collected)

func register_player_snake(snake):
	if snake not in player_snakes:
		player_snakes.append(snake)

func unregister_player_snake(snake):
	player_snakes.erase(snake)
	
	if selected_snake == snake:
		selected_snake = null
	
	check_level_failed()


func check_level_failed():
	if player_snakes.is_empty():
		level_failed.emit()

func _on_player_snake_exited():
	if stars_collected > 0:
		level_completed.emit()
