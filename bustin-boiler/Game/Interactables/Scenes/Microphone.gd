extends StaticBody3D

@export var tug_dist: float = 0.25
@export var down_pos: float = -1.5
@export var visuals: Node3D

var start_pos: Vector3
var target_pos: Vector3
var is_dragging: bool = false

func _ready() -> void:
	if visuals:
		start_pos = visuals.global_position
		target_pos = start_pos

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("Interact"):
		is_dragging = false

	if event is InputEventMouseMotion and is_dragging:
		target_pos.y = clamp(target_pos.y - event.relative.y * 0.005, start_pos.y - tug_dist, start_pos.y)
		if visuals:
			global_position = target_pos

func _on_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event.is_action_pressed("Interact"):
		is_dragging = true
