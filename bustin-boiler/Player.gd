extends Node3D

@export var player_camera: Camera3D
@export var sensitivity: float = 2.5
@export var max_rotation: float = 70
@export var min_rotation: float = -70

@export var left_area: ColorRect
@export var right_area: ColorRect

var scroll_dir: float = 0.0
var current_dir: float = 0.0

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

func _process(delta: float) -> void:
	current_dir = lerp(current_dir, scroll_dir, 0.15)
	player_camera.rotate_y(current_dir * sensitivity * delta)
	player_camera.rotation.y = clamp(player_camera.rotation.y, deg_to_rad(min_rotation), deg_to_rad(max_rotation))
