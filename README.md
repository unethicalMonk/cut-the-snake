# Cut the Snake

Cut the Snake is a strategic 2D puzzle game built with Godot where you control a snake, split it into multiple snakes, collect stars, avoid enemy snakes, and reach the exit.

The game focuses on planning, positioning, and efficient movement. Every split changes the way you approach the level, making each move an important part of the strategy.

## Features

- Strategic snake-splitting mechanics
- Control multiple player snakes
- Select and switch between split snakes
- Collect stars to complete levels
- Enemy snakes with A* pathfinding
- Enemy detection and pursuit system
- Snake body damage and segment removal
- Head collision and snake elimination
- Multiple levels with progression
- Level unlock and completion system
- Level restart and exit functionality
- Pause, resume, and level-failure screens
- Star collection tracking
- Dynamic level loading
- Grid-based enemy navigation
- Tile-based wall detection for pathfinding

## Gameplay

The objective is to guide your snake through each level while collecting the required stars and reaching the exit.

### Splitting the Snake

You can cut the snake at one of its body segments. The section behind the selected segment becomes a new snake with its own head.

After splitting, you can select between the available snakes and control them individually.

This mechanic allows you to:

- Reach different areas of the map
- Collect stars from separate locations
- Navigate around obstacles
- Avoid or outmaneuver enemy snakes
- Create new strategic routes

### Enemy Snakes

Enemy snakes use `AStarGrid2D` to navigate through the level.

They:

- Detect nearby player snakes
- Select the closest visible player snake as a target
- Calculate a path using A*
- Navigate around walls
- Damage player body segments on contact
- Eliminate a player snake when its head is attacked

## Level System

Levels are loaded dynamically using the `LevelManager`.

Each level follows the naming convention:

```text
res://Levels/level_1.tscn
res://Levels/level_2.tscn
res://Levels/level_3.tscn
...