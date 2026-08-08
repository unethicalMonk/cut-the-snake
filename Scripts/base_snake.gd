extends Node2D
class_name BaseSnake

const PLAYER_SNAKE_SCENE = preload("res://Scenes/player_snake.tscn")
const BODY_SEGMENT_SCENE = preload("res://Scenes/body_segment.tscn")
const HEAD_Z = 2
const SEG_Z = 1

@export var body_segment: PackedScene
@export var initial_length := 5
@export var SPEED := 200.0
@export var spacing := 10 
@export var generate_body_on_ready := true
@export var init_body_direction := Vector2.RIGHT

@onready var head = $Head

var segments = []
var path = []

func record_head_path():
	path.push_front(head.global_position)

func update_segments():
	for i in range(segments.size()):
		var path_index = (i + 1) * spacing
		if path_index < path.size():
			segments[i].global_position = path[path_index]

func trim_path():
	var max_length = (segments.size() + 1) * spacing + 10
	while(path.size() > max_length):
		path.pop_back()

func initialize_path():
	path.clear()
	var total_points = (initial_length + 5) * spacing
	for i in range(total_points):
		var pos = head.global_position + init_body_direction * 4*i
		path.append(pos)

func damage_at_segment(segment):
	var idx = segments.find(segment)
	
	if idx == -1:
		return
	
	for i in range(segments.size()-1, idx-1, -1):
		segments[i].queue_free()
		segments.remove_at(i)

func die():
	if is_in_group("player_snakes"):
		LevelManager.unregister_player_snake(self)
	queue_free()
