extends Node2D
const grid_size = 64
const grid_width = 12
const grid_height = 8
var time = 60.0
var gameover = false
@onready var timer_label = $UI/timerLabel
var grid = []
var win = false
@onready var victory = $UI/VictoryLabel
func _ready():
	gridstart()
	victory.visible = false
	queue_redraw()
func _process(delta):
	if gameover:
		return
	time -= delta
	timer_label.text = str(ceil(time)) + " s"
	if time <= 0:
		time = 0
		gameover = true
		timer_label.text = "time's upp!!!"
func gridstart():
	grid.clear()
	for y in range(grid_height):
		var row = []
		for x in range(grid_width):
			row.append("empty")
		grid.append(row)
func checkwin():
	var crystals = get_tree().get_nodes_in_group("crystals")
	if crystals.is_empty():
		return
	for crystal in crystals:
		if not crystal.is_active:
			return
	win = true
	victory.visible = true
func _draw():
	var board_width = grid_width * grid_size
	var board_height = grid_width * grid_size
	var startx = (1152-board_width)/2
	var starty = (648 - board_height)/2
	for y in range(grid_height):
		for x in range(grid_width):
			var rect = Rect2(startx + x * grid_size, starty + y * grid_size,grid_size,grid_size)
			draw_rect(rect, Color("#151d30"),true)
			draw_rect(rect,Color("#34415c"),false,1.0)
