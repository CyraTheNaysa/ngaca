extends Node2D
@export var laserdirection = Vector2.RIGHT
@export var emitter: Node2D
@export var stepsize = 4.0
@export var detectionradius = 24
@export var maxsteps = 3000

var laserparts = []
func _ready():
	call_deferred("calculatelaser")
func calculatelaser():
	laserparts.clear()
	var mirrors = get_tree().get_nodes_in_group("mirrors")
	var walls = get_tree().get_nodes_in_group("walls")
	var crystals = get_tree().get_nodes_in_group("crystals")
	var prisms = get_tree().get_nodes_in_group("prisms")
	
	for crystal in crystals:
		crystal.deactivate()
	var beams = [{"position": to_local(emitter.global_position), "direction": laserdirection.normalized()}]
	while not beams.is_empty():
		var beam = beams.pop_front()
		var currentposition = beam["position"]
		var direction = beam["direction"]
		var currentpart = [currentposition]
		var touched = []
		var visited = []
		for i in range(maxsteps):
			currentposition += direction * stepsize
			for obj in touched.duplicate():
				if currentposition.distance_to(to_local(obj.global_position))>detectionradius * 1.5:
					touched.erase(obj)
			var state = str(roundi(currentposition.x)) + "," + str(roundi(currentposition.y)) + str(direction)
			if state in visited:
				break
			visited.append(state)
			var stopped = false
			for wall in walls:
				var wallpos = to_local(wall.global_position)
				if currentposition.distance_to(wallpos) <= detectionradius:
					print("LASER BLOCKED BY WALL: ", wall.name)
					print("WALL POSITION: ", wallpos)
					print("DISTANCE: ", currentposition.distance_to(wallpos))
					stopped = true
					break
			if stopped:
				currentpart.append(currentposition)
				break
			for crystal in crystals:
				var crystalpos = to_local(crystal.global_position)
				if currentposition.distance_to(crystalpos) <= detectionradius:
					if crystal not in touched:
						crystal.activate()
						touched.append(crystal)
			for prism in prisms:
				var prismpos = to_local(prism.global_position)
				if currentposition.distance_to(prismpos) <= detectionradius:
					if prism not in touched:
						var splitdirection = prism.splitdirection(direction)
						beams.append({"position":currentposition, "direction": splitdirection[0]})
						beams.append({"position": currentposition, "direction": splitdirection[1]})
						stopped = true
						break
			if stopped:
				currentpart.append(currentposition)
				break
			for mirror in mirrors:
				var mirrorpos = to_local(mirror.global_position)
				if currentposition.distance_to(mirrorpos) <= detectionradius:
					if mirror not in touched:
						direction = mirror.reflect_direction(direction).normalized()
						touched.append(mirror)
						break
					currentpart.append(currentposition)
								
			queue_redraw()
			get_parent().checkwin()
			
func _draw():
	for part in laserparts:
		for i in range(part.size() - 1):
			draw_line(part[i], part[i+1],Color("cyan"),10.0)
			draw_line(part[i],part[i+1],Color("cyan"),4.0)
			
			
