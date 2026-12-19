extends Node2D
const grid_size = 64
const grid_width = 12
const grid_height = 8
const grid_origin = Vector2(192,69)
var laser_start = Vector2(224,292)
var laser_direction = Vector2.RIGHT
var laserparts = []
func _ready():
	calculatelaser()
func calculatelaser():
	laserparts.clear()
	for crystal in get_tree().get_nodes_in_group("crystals"):
		crystal.deactivate()
	var mirrors = get_tree().get_nodes_in_group("mirrors")
	var walls = get_tree().get_nodes_in_group("walls")
	var crystals = get_tree().get_nodes_in_group("crystals")
	var prisms = get_tree().get_nodes_in_group("prisms")
	var beams = [{"position":laser_start, "direction": laser_direction}]
	var visited = []
	while not beams.is_empty():
		var beam = beams.pop_front()
		var current_position = beam["position"]
		var direction = beam["direction"]
		var currentpart = [current_position]
		for i in range(100):
			current_position += direction * grid_size
			var cell = Vector2i(int((current_position.x - grid_origin.x)/grid_size),int((current_position.y - grid_origin.y)/grid_size))
			if cell.x < 0 or cell.x >= grid_width:
				break
			if cell.x < 0 or cell.x >= grid_height:
				break
			currentpart.append(current_position)
			var blocked = false
			for wall in walls:
				var wall_cell = Vector2i(int((wall.global_position.x - grid_origin.x)/grid_size),int((wall.global_position.y - grid_origin.y)/grid_size))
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
			var hit_prism = false
			for prism in prisms:
				var prism_cell = Vector2i(int((prism.global_position.x - grid_origin.x)/grid_size), int((prism.global_position.y - grid_origin.y)/grid_size))
				if cell == prism_cell:
					var splitdirection = prism.splitdirection(direction)
					beams.append({"position": current_position,"direction": splitdirection[0]})
					beams.append({"position": current_position,"direction": splitdirection[1]})
					hit_prism = true
					break
			if hit_prism:
				break
			for mirror in mirrors:
				var mirror_cell = Vector2i(int((mirror.global_position.x - grid_origin.x)/grid_size), int((mirror.global_position.y - grid_origin.y)/grid_size))
				if cell == mirror_cell:
					direction = mirror.reflect_direction(direction)
					break
		laserparts.append(currentpart)
	queue_redraw()
	get_parent().checkwin()
func _draw():
	for part in laserparts:
		for i in range(part.size() - 1):
			draw_line(part[i],part[i+1],Color("cyan"),10.0)
			draw_line(part[i],part[i+1],Color("cyan"),4.0)
