extends Node2D
@export var direction = Vector2.RIGHT
func getlaser_direction():
	return direction.normalized()
