extends Node3D

@export var player_camera: Camera3D
@export var sensitivity: float = 2
@export var angles: Array[int] = [-70, 0, 70]
@export var tween_duration: float = 0.75
@export var rotation_delay: float = 1.0

@export var left_area: ColorRect
@export var right_area: ColorRect

var scroll_dir: float = 0.0
var current_index: int = 1
var is_rotating: bool = false

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED)
	
	for area: ColorRect in [left_area, right_area]:
		area.mouse_entered.connect(_manage_camera_dir.bind(area, true))
		area.mouse_exited.connect(_manage_camera_dir.bind(area, false))

func _manage_camera_dir(area: ColorRect, entered_area: bool) -> void:
	if entered_area:
		if area == left_area:
			scroll_dir = 1.0
		elif area == right_area:
			scroll_dir = -1.0
	else:
		scroll_dir = 0.0
	
	if is_rotating:
		return
	
	is_rotating = true
	while scroll_dir:
		current_index = clamp(current_index + scroll_dir, 0, angles.size() - 1)
		_step_angle()
		await get_tree().create_timer(rotation_delay).timeout
	is_rotating = false

func _step_angle():
	var tween = create_tween()
	
	tween.tween_property(\
		player_camera, \
		"rotation_degrees:y", \
		angles[current_index], \
		tween_duration).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
