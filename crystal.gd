extends Node2D
@onready var sprite = $Sprite2D
@export var inactive_texture: Texture2D
@export var active_texture: Texture2D
var is_active = false

func _ready():
	add_to_group("crystals")
	sprite.texture = inactive_texture
func activate():
	is_active = true
	sprite.texture = active_texture
func deactivate():
	is_active = false
	sprite.texture = inactive_texture
