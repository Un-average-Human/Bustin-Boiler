extends Node3D

@export var player_camera: Camera3D
@export var left_area: ColorRect
@export var right_area: ColorRect
@export var top_area: ColorRect
@export var bottom_area: ColorRect

@export var max_angle := Vector2(140, 30)
@export var min_angle := Vector2(-140, -15)
@export var camera_speed := 150.0
@export var smoothing := 20.0

var is_rot_locked: bool
var speed := Vector2.ZERO
var target := Vector2.ZERO

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED)
	
	SignalBus.lock_camera.connect(func(capture: bool = false):
		is_rot_locked = true
		if capture:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED))
		
	SignalBus.unlock_camera.connect(func(capture: bool = false):
		is_rot_locked = false
		if capture:
			Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED))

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
	
	var left := left_area.get_global_rect()
	if left.has_point(mouse):
		dir.x += remap(mouse.x, left.end.x, left.position.x, 0.0, 1.0)
	
	var right := right_area.get_global_rect()
	if right.has_point(mouse):
		dir.x -= remap(mouse.x, right.position.x, right.end.x, 0.0, 1.0)
	
	var top := top_area.get_global_rect()
	if top.has_point(mouse):
		dir.y += remap(mouse.y, top.end.y, top.position.y, 0.0, 1.0)
	
	var bottom := bottom_area.get_global_rect()
	if bottom.has_point(mouse):
		dir.y -= remap(mouse.y, bottom.position.y, bottom.end.y, 0.0, 1.0)
	
	return dir
