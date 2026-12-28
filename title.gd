extends Node2D
func _ready():
	var title = $Title
	var ogpos = title.position
	var tween = create_tween().set_loops()
	tween.tween_property(title,"position:y",ogpos.y - 12, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(title,"position:y", ogpos.y + 12,1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
func _on_texture_button_pressed():
	get_tree().change_scene_to_file("res://level_1.tscn")
