extends Node3D

@export_group("Camera")
@export_subgroup("Main Camera")
@export var player_camera: Camera3D
@export var angles: Array[Vector3] = [
	Vector3(0, -70, 0), 
	Vector3.ZERO, 
	Vector3(-15, 70, 0), 
	Vector3(-15, 140, 0)]

@export_subgroup("Visuals")
@export var tween_duration: float = 0.25
@export var rotation_delay: float = 0.25

@export_group("Controls")
@export var left_area: ColorRect
@export var right_area: ColorRect

var scroll_dir: float = 0.0
var current_index: int = 0
var is_rotating: bool = false
var rotation_locked: bool = false

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED)
	
	current_index = angles.find(Vector3.ZERO)
	
	for area: ColorRect in [left_area, right_area]:
		area.mouse_entered.connect(_manage_camera_dir.bind(area, true))
		area.mouse_exited.connect(_manage_camera_dir.bind(area, false))
	
	SignalBus.lock_camera.connect(func(): 
		rotation_locked = true)
	SignalBus.unlock_camera.connect(func():
		rotation_locked = false)

func _unhandled_input(event: InputEvent) -> void:
	
	if Input.is_key_pressed(KEY_ESCAPE) and Input.mouse_mode == Input.MOUSE_MODE_CONFINED:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _manage_camera_dir(area: ColorRect, entered_area: bool) -> void:
	if rotation_locked:
		return
	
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
		"rotation_degrees", \
		angles[current_index], \
		tween_duration).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
