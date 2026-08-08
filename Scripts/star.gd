extends Area2D


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("snake_head"):
		LevelManager.collect_star()
		queue_free()
