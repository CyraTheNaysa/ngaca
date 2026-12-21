extends Area2D
var rotationstep = 0
func _ready():
	input_pickable = true
	add_to_group("mirrors")

func _input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			rotate_mirror()
		
func rotate_mirror():
	rotationstep = (rotationstep + 1)%2
	rotation_degrees = rotationstep * 90
	get_parent().get_node("laser").calculatelaser()
	get_parent().addmove()
func reflect_direction(direction:Vector2) ->Vector2:
	if rotationstep == 0:
		return Vector2(-direction.y, -direction.x)
	else:
		return Vector2(direction.y, direction.x)
