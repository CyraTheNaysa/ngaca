extends Node2D
func _ready():
	add_to_group("prisms")
func splitdirection(direction: Vector2) -> Array:
	var splitdirection = Vector2(-direction.y,direction.x)
	return[direction,splitdirection]
