extends StaticBody3D

@export var tug_dist: float = 0.25
@export var down_pos: float = -1.5
@export var visuals: Node3D
@export var smoothing: float = 12.0

var start_pos: Vector3
var target_pos: Vector3

var current_speed: float = 0.0

var is_dragging: bool = false

func _ready() -> void:
	if visuals:
		start_pos = visuals.global_position
		target_pos = start_pos

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("Interact"):
		is_dragging = false
		target_pos = start_pos

	if event is InputEventMouseMotion and is_dragging:
		target_pos.y = clamp(target_pos.y - event.relative.y * 0.005, start_pos.y - tug_dist, start_pos.y)

func _on_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event.is_action_pressed("Interact"):
		is_dragging = true

func _process(delta: float) -> void:
	var target_speed := (target_pos - global_position) * smoothing
	current_speed = lerpf(current_speed, target_speed.y, delta * smoothing)
	global_position.y += current_speed * delta
