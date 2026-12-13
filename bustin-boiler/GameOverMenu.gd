extends Control
class_name GameOverMenu

@export var death_message_label: Label
@export var quit_btn: Button
@export var restart_btn: Button
@export var tween_duration: float = 1.0

var starter_pos: Vector2
const MAIN_SCENE = preload("uid://cqkju2fs0d2j0")

func _ready() -> void:
	starter_pos.y = global_position.y - get_viewport_rect().size.y
	global_position = starter_pos
	
	quit_btn.pressed.connect(func(): get_tree().quit())
	restart_btn.pressed.connect(func():
		get_tree().change_scene_to_packed(MAIN_SCENE)
		print("Changing scenes"))

func show_game_over_menu(message: String):
	death_message_label.text = message
	
	var tween = create_tween()
	tween.tween_property(self, "global_position", Vector2.ZERO, tween_duration)\
	.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
