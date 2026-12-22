extends Node2D
const grid_size = 64
const grid_width = 12
const grid_height = 8
var time = 5.0
var gameover = false
@onready var timer_label = $UI/timerLabel
@onready var game_over_panel = $UI/gameover
var grid = []
var win = false
@onready var victory = $UI/victory
@onready var restart = $UI/gameover/restart
@export var nextlevelscene: PackedScene
@onready var pause = $UI/pause
@onready var pausebutton = $UI/pausebutton
@export var nextbutton_text = "Next Level"
var is_paused = false
var movecounter = 0
@onready var movelabel = $UI/movelabel
func _ready():
	gridstart()
	victory.visible = false
	queue_redraw()
	$UI/victory/nextlevel.text = nextbutton_text
	pausebutton.pressed.connect(pausegame)
	$UI/pause/resumebutton.pressed.connect(resumegame)
	$UI/pause/restartbutton.pressed.connect(restartgame)
	$UI/pause/mainmenubutton.pressed.connect(returntotitle)
	restart.pressed.connect(restartgame)
	$UI/victory/nextlevel.pressed.connect(nextlevel)
func _process(delta):
	if gameover:
		return
	time -= delta
	timer_label.text = str(ceil(time)) + " s"
	if time <= 0:
		time = 0
		gameover = true
		timer_label.text = "Next Level"
		game_over_panel.show()
func gridstart():
	grid.clear()
	for y in range(grid_height):
		var row = []
		for x in range(grid_width):
			row.append("empty")
		grid.append(row)
func checkwin():
	if gameover:
		return
	var crystals = get_tree().get_nodes_in_group("crystals")
	if crystals.is_empty():
		return
	for crystal in crystals:
		if not crystal.is_active:
			return
	win = true
	gameover = true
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
func restartgame():
	get_tree().paused = false
	get_tree().reload_current_scene()
func nextlevel():
	if nextlevelscene:
		get_tree().paused = false
		call_deferred("changetonextlevel")
func changetonextlevel():
	get_tree().change_scene_to_packed(nextlevelscene)
func pausegame():
	if gameover:
		return
	is_paused = true
	get_tree().paused = true
	pause.show()

func resumegame():
	is_paused = false
	get_tree().paused = false
	pause.hide()
func returntotitle():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://title.tscn")
func addmove():
	movecounter += 1
	movelabel.text = "Moves: " + str(movecounter)
