extends Node2D
@export var laserdirection = Vector2.RIGHT
@export var emitter: Node2D
@export var stepsize = 4.0
@export var detectionradius = 24
@export var maxsteps = 3000

var laserparts = []
func _ready():
	emitter = get_tree().current_scene.find_child("Emitter",true,false)
	call_deferred("calculatelaser")
func calculatelaser():
	print("Laser Calculation started")
	laserparts.clear()
	var mirrors = get_tree().get_nodes_in_group("mirrors")
	var walls = get_tree().get_nodes_in_group("walls")
	var crystals = get_tree().get_nodes_in_group("crystals")
	var prisms = get_tree().get_nodes_in_group("prisms")
	
	for crystal in crystals:
		crystal.deactivate()
	var beams = [{"position": to_local(emitter.global_position), "direction": laserdirection.normalized()}]
	var initialstate = str(roundi(beams[0]["position"].x/stepsize)) + "," + str(roundi(beams[0]["position"].y /stepsize)) + "," + str(roundf(beams[0]["direction"].x * 100))+"," + str(roundf(beams[0]["direction"].y * 100))
	var totalbeams = 0
	var processedstates = {}
	var queuedstates ={}
	queuedstates[initialstate] = true
	while not beams.is_empty() and totalbeams < 100:
		totalbeams += 1
		print("Beams remaining: ", beams.size())
		var beam = beams.pop_front()
		var currentposition = beam["position"]
		var direction = beam["direction"]
		var currentpart = [currentposition]
		var touched = []
		var visited = []
		if beam.has("sourceprism"):
			touched.append(beam["sourceprism"])
		var beamstate = str(roundi(currentposition.x / stepsize)) + "," + str(roundi(currentposition.y / stepsize)) +"," + str(roundf(direction.x * 100)) + "," + str(roundf(direction.y * 100))
		queuedstates.erase(beamstate)
		processedstates[beamstate] = true
		for i in range(maxsteps):
			currentposition += direction * stepsize
			for obj in touched.duplicate():
				if currentposition.distance_to(to_local(obj.global_position))>detectionradius * 1.5:
					touched.erase(obj)
			var state = str(roundi(currentposition.x / stepsize)) + "," + str(roundi(currentposition.y / stepsize)) + "," + str(roundf(direction.x * 100)) +"," + str(roundf(direction.y *100))
			if state in visited:
				break
			visited.append(state)
			var stopped = false
			for wall in walls:
				var wallpos = to_local(wall.global_position)
				if currentposition.distance_to(wallpos) <= detectionradius:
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
						for newdirection in splitdirection:
							var newstate = str(roundi(currentposition.x / stepsize)) + "," + str(roundi(newdirection.x * 100)) + "," + str(roundf(newdirection.y * 100))
							if not processedstates.has(newstate) and not queuedstates.has(newstate):
								queuedstates[newstate] = true
								beams.append({"position": currentposition,"direction":newdirection,"sourceprisms":prism})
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
						currentposition = mirrorpos
						break
			currentpart.append(currentposition)
		laserparts.append(currentpart)
								
	queue_redraw()
	get_parent().checkwin()
	print("Laser Calculation finished")	
func _draw():
	for part in laserparts:
		for i in range(part.size() - 1):
			draw_line(part[i], part[i+1],Color("cyan"),10.0)
			draw_line(part[i],part[i+1],Color("cyan"),4.0)
			
			
