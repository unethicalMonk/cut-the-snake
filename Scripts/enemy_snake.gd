extends BaseSnake

const PATH_UPDATE_TIME := 0.25

@export var tile_map: TileMapLayer
@export var player_snake: Node2D
@export var detection_radius := 300.0

var is_selected := true

var astar_grid:= AStarGrid2D.new()
var current_path: Array[Vector2i] = []
var current_target_index := 0
var path_update_timer := 0.0


func _ready() -> void:
	setup_astar()
	initialize_path()
	generate_initial_body()
	update_segments()

func setup_astar():
	var used_rect = Rect2i(0, 0, 36, 20)
	astar_grid.region = used_rect
	astar_grid.cell_size = tile_map.tile_set.tile_size
	astar_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_AT_LEAST_ONE_WALKABLE
	#astar_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	#astar_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	astar_grid.update()
	
	print("Region: ", astar_grid.region)
	
	for x in used_rect.size.x:
		for y in used_rect.size.y:
			var cell = Vector2i(
				x + used_rect.position.x,
				y + used_rect.position.y
			)
			var tile_data = tile_map.get_cell_tile_data(cell)
			if tile_data == null:
				continue
			if tile_data.get_custom_data("is_wall"):
				astar_grid.set_point_solid(cell, true)

func world_to_cell(world_pos: Vector2) -> Vector2i:
	return tile_map.local_to_map(
		tile_map.to_local(world_pos)
	)

func cell_to_world(cell: Vector2i) -> Vector2:
	return tile_map.to_global(
		tile_map.map_to_local(cell)
	)

func update_astar_path():
	var start_cell = world_to_cell(head.global_position)
	
	var target_snake = get_closest_snake()
	if target_snake == null:
		return
		
	var target_cell = world_to_cell(
		target_snake.head.global_position
	)
	
	if not is_cell_inside_region(start_cell):
		return
	if not is_cell_inside_region(target_cell):
		return
	
	current_path = astar_grid.get_id_path(
		start_cell,
		target_cell
	)
	
	if current_path.size() > 1:
		current_path.remove_at(0)
		
	current_target_index = 0

func is_cell_inside_region(cell: Vector2i) -> bool:
	return astar_grid.region.has_point(cell)	

func get_closest_snake():
	var snakes = get_tree().get_nodes_in_group("player_snakes")
	if snakes.is_empty():
		return null
	
	var closest_snake = null
	var closest_dist = INF
	
	for snake in snakes:
		var dist = head.global_position.distance_squared_to(snake.head.global_position)
		if dist > detection_radius * detection_radius:
			continue
		if dist < closest_dist:
			closest_dist = dist
			closest_snake = snake
			
	return closest_snake
	

func move_head(delta: float) -> void:
	path_update_timer += delta
	if path_update_timer >= PATH_UPDATE_TIME:
		path_update_timer = 0.0
		update_astar_path()
	
	if current_path.is_empty():
		return
	
	if current_target_index >= current_path.size():
		return
	
	var target_cell = current_path[current_target_index]
	var target_position = cell_to_world(target_cell)
	var dir = target_position - head.global_position
	
	if dir.length() < 4:
		current_target_index += 1
		return
	
	head.velocity = dir.normalized() * SPEED
	head.move_and_slide()
	
	if head.get_real_velocity() != Vector2.ZERO:
		record_head_path()

func generate_initial_body():
	for i in range(initial_length):
		var seg = BODY_SEGMENT_SCENE.instantiate()
		seg.owner_snake = self
		seg.z_index = SEG_Z
		head.z_index = HEAD_Z
		add_child(seg)
		
		segments.append(seg)
		
func _on_attack_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("snake_segment"):
		if area.owner_snake == self:
			return
			
		var snake = area.get_parent()
		snake.damage_at_segment(area)

func _on_attack_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("snake_head"):
		var snake = body.get_parent()
		snake.die()

func _physics_process(delta: float) -> void:
	move_head(delta)
	update_segments()
	trim_path()
