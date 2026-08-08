extends BaseSnake

var is_selected := true

func _ready() -> void:
	head.head_clicked.connect(_on_head_clicked)
	LevelManager.register_player_snake(self)
	
	if generate_body_on_ready:
		initialize_path()
		generate_initial_body()
		update_segments()

func move_head(delta: float) -> void:
	var dir = Input.get_vector("Left", "Right", "Up", "Down")
	if dir:
		head.velocity = dir * SPEED
	else:
		head.velocity.x = move_toward(head.velocity.x, 0, SPEED)
		head.velocity.y = move_toward(head.velocity.y, 0, SPEED)

	head.move_and_slide()
	if (head.get_real_velocity() != Vector2.ZERO): record_head_path()


func grow():
	if not is_selected:
		return
		
	var seg = BODY_SEGMENT_SCENE.instantiate()
	seg.owner_snake = self
	seg.z_index = SEG_Z
	head.z_index = HEAD_Z
	seg.name = "BodySegment" + str(segments.size())
	add_child(seg)
	
	if segments.size() > 0:
		seg.global_position = segments[-1].global_position
	else:
		seg.global_position = head.global_position
	
	seg.segment_clicked.connect(_on_segment_clicked)
	segments.append(seg)

func generate_initial_body():
	for i in range(initial_length):
		var seg = BODY_SEGMENT_SCENE.instantiate()
		seg.owner_snake = self
		seg.z_index = SEG_Z
		head.z_index = HEAD_Z
		add_child(seg)
		
		seg.segment_clicked.connect(_on_segment_clicked)
		segments.append(seg)

func _on_segment_clicked(clicked_segment):
	if not is_selected:
		return
	
	split_at_segment(clicked_segment)

func split_at_segment(clicked_segment):
	var split_idx = segments.find(clicked_segment)
	if split_idx == -1:
		print("Not found")
		return
	
	var new_head_pos = clicked_segment.global_position
	var new_segments = segments.slice(split_idx + 1)
	segments = segments.slice(0, split_idx)
	
	var new_snake = PLAYER_SNAKE_SCENE.instantiate()
	new_snake.generate_body_on_ready = false
	add_sibling(new_snake)
	
	new_snake.global_position = new_head_pos
	
	for seg in new_segments:
		seg.reparent(new_snake)
		if seg.segment_clicked.is_connected(_on_segment_clicked):
			seg.segment_clicked.disconnect(_on_segment_clicked)
		seg.segment_clicked.connect(new_snake._on_segment_clicked)
		
	new_snake.segments = new_segments
	
	var path_start = (split_idx + 1) * spacing
	new_snake.path = path.slice(path_start)
	
	LevelManager.select_snake(new_snake)
	
	clicked_segment.queue_free()

func _physics_process(delta: float) -> void:
	if not is_selected:
		return
		
	move_head(delta)
	update_segments()
	trim_path()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Grow"):
		grow()


func _on_head_clicked():
	LevelManager.select_snake(self)
