extends Node2D
const grid_size = 64
const grid_width = 12
const grid_height = 8
const grid_origin = Vector2(192,69)
var laser_start = Vector2(224,292)
var laser_direction = Vector2.RIGHT
var laser_points = []
func _ready():
	calculatelaser()
func calculatelaser():
	laser_points.clear()
	for crystal in get_tree().get_nodes_in_group("crystals"):
		crystal.deactivate()
	var current_position = laser_start
	var direction = laser_direction
	var mirrors = get_tree().get_nodes_in_group("mirrors")
	var walls = get_tree().get_nodes_in_group("walls")
	var crystals = get_tree().get_nodes_in_group("crystals")
	var visited = []
	laser_points.append(current_position)
	for i in range(100):
		current_position += direction * grid_size
		var cell = Vector2i(int((current_position.x - grid_origin.x)/grid_size),int((current_position.y - grid_origin.y)/grid_size))
		if cell.x < 0 or cell.x >= grid_width:
			break
		if cell.y < 0 or cell.y >= grid_height:
			break
		laser_points.append(current_position)
		var blocked = false
		for wall in walls:
			var wall_cell = Vector2i(int((wall.global_position.x - grid_origin.x)/grid_size), int((wall.global_position.y - grid_origin.y)/grid_size))
			if cell == wall_cell:
				blocked = true
				break
		if blocked:
			break
		for crystal in crystals:
			var crystal_cell = Vector2i(int((crystal.global_position.x - grid_origin.x)/grid_size),int((crystal.global_position.y - grid_origin.y)/grid_size))
			if cell == crystal_cell:
				crystal.activate()
		var state = str(cell) + str(direction)
		if state in visited:
			break
		visited.append(state)
		for mirror in mirrors:
			var mirror_cell = Vector2i(int((mirror.global_position.x - grid_origin.x)/grid_size), int((mirror.global_position.y - grid_origin.y)/grid_size))
			if cell == mirror_cell:
				direction = mirror.reflect_direction(direction)
				break
	queue_redraw()
	get_parent().checkwin()
func _draw():
	for i in range(laser_points.size()-1):
		draw_line(laser_points[i],laser_points[i+1],Color("#0088ff"),10.0)
