extends Node

var unlocked_levels : int = 1
var level_stars := {}
var current_level_num := 0
var current_level_path := ""

func save_level_stars(level_num: int, stars: int):
	var previous = level_stars.get(level_num, 0)
	level_stars[level_num] = max(previous, stars)
