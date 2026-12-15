extends Node3D

@export var player_camera: Camera3D
@export var left_area: ColorRect
@export var right_area: ColorRect
@export var top_area: ColorRect
@export var bottom_area: ColorRect

@export var max_angle := Vector2(140, 30)
@export var min_angle := Vector2(-70, -15)
@export var camera_speed := 100.0
@export var smoothing := 10.0

var is_rot_locked: bool
var speed := Vector2.ZERO
var target := Vector2.ZERO

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED)
	
	SignalBus.lock_camera.connect(func(): is_rot_locked = true)
	SignalBus.unlock_camera.connect(func(): is_rot_locked = false)

func _process(delta: float) -> void:
	var dir: Vector2
	if is_rot_locked:
		dir = Vector2.ZERO
	else:
		dir = _get_dir()
		
	speed = speed.lerp(dir * camera_speed, delta * smoothing)
	target = (target + speed * delta).clamp(min_angle, max_angle)
	
	player_camera.rotation_degrees.y = lerpf(player_camera.rotation_degrees.y, target.x, delta * smoothing)
	player_camera.rotation_degrees.x = lerpf(player_camera.rotation_degrees.x, target.y, delta * smoothing)

func _get_dir() -> Vector2:
	var mouse := get_viewport().get_mouse_position()
	var dir := Vector2.ZERO
	
	if left_area.get_global_rect().has_point(mouse):
		dir.x += 1.0
	if right_area.get_global_rect().has_point(mouse):
		dir.x -= 1.0
	if top_area.get_global_rect().has_point(mouse):
		dir.y += 1.0
	if bottom_area.get_global_rect().has_point(mouse):
		dir.y -= 1.0
	
	return dir
