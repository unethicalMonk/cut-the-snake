extends CanvasLayer


@onready var star_label: Label = %StarLabel

func _ready() -> void:
	LevelManager.stars_changed.connect(update_count)
	update_count(LevelManager.stars_collected)

func update_count(count):
	star_label.text = "Stars: " + str(count)
