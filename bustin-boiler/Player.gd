extends Node3D

@export var player_camera: Camera3D
@export var available_angles: Array[int] = [-70, 0, 70]
@export var turn_duration: float = 0.75
@export var hold_delay: float = 1.0

@export var left_area: ColorRect
@export var right_area: ColorRect

var scroll_dir: int = 0
var current_angle: int = 0
var loop_tween: Tween
var turn_tween: Tween

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED)
	
	for area: ColorRect in [left_area, right_area]:
		area.mouse_entered.connect(_manage_camera_rot.bind(area, true))
		area.mouse_exited.connect(_manage_camera_rot.bind(area, false))

func _manage_camera_rot(area: ColorRect, entered_area: bool) -> void:
	if entered_area:
		if area == left_area:
			scroll_dir = 1
		else:
			scroll_dir = -1
		
		var dir := scroll_dir
		
		while scroll_dir == dir:
			_step()
			await get_tree().create_timer(hold_delay).timeout
	else:
		scroll_dir = 0

func _step() -> void:
	var index: int = clamp(available_angles.find(current_angle) + scroll_dir, 0, available_angles.size() - 1)
	current_angle = available_angles[index]
	
	if turn_tween:
		turn_tween.kill()
	turn_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	turn_tween.tween_property(player_camera, "rotation:y", float(deg_to_rad(current_angle)), turn_duration)
