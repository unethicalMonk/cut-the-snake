extends Control

@onready var clip_control = $LevelMenu/ClipControl
@onready var grid_hbox = %GridHBox

var num_grids = 1
var current_grid = 1
var grid_width = 528

func _ready() -> void:
	num_grids = grid_hbox.get_child_count()
	grid_width = grid_hbox.custom_minimum_size.x
	setup_level_box()
	connect_level_selected_to_level_box()

func setup_level_box():
	for grid in grid_hbox.get_children():
		for box in grid.get_children():
			box.level_num = grid.get_index() * grid.get_child_count() + box.get_index() + 1
			box.locked = false

func connect_level_selected_to_level_box():
	for grid in grid_hbox.get_children():
		for box in grid.get_children():
			box.connect("level_selected", change_level)

func change_level(level_num : int):	
	LevelManager.load_level(level_num)
	hide()

func _on_back_button_pressed() -> void:
	if current_grid > 1:
		current_grid -= 1
		animateGridPosition(grid_hbox.position.x + grid_width)

func _on_next_button_pressed() -> void:
	if current_grid < num_grids:
		current_grid += 1
		animateGridPosition(grid_hbox.position.x - grid_width)


func animateGridPosition(finalValue):
	create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(
		grid_hbox, "position:x", finalValue, 0.5
	)
