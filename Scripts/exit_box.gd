extends Area2D

signal player_snake_exited

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("snake_head"):
		var snake = body.get_parent()
		
		if snake.is_in_group("player_snakes"):
			player_snake_exited.emit()
