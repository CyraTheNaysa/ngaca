extends Node2D
const grid_size = 64
const grid_width = 12
const grid_height = 8
var grid = []
func _ready():
	gridstart()
	queue_redraw()
func gridstart():
	grid.clear()
	for y in range(grid_height):
		var row = []
		for x in range(grid_width):
			row.append("empty")
		grid.append(row)

func _draw():
	var board_width = grid_width * grid_size
	var board_height = grid_height * grid_size
	var startx = (1152-board_width)/2
	var starty = (648 - board_height)/2
	for y in range(grid_height):
		for x in range(grid_width):
			var rect = Rect2(startx + x * grid_size, starty + y * grid_size,grid_size,grid_size)
			draw_rect(rect, Color("#151d30"),true)
			draw_rect(rect,Color("#34415c"),false,1.0)
