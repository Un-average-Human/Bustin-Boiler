extends StaticBody3D

@export_group("Microphone")
@export var tug_dist: float = 0.1
@export var down_pos: float = -1.0
@export var visuals: Node3D
@export var smoothing: float = 12.0

@export_group("Rope")
@export var rope: Node3D
@export var rope_anchor_point: Marker3D

var start_pos: Vector3
var target_pos: Vector3
var rest_pos: Vector3

var current_speed: float = 0.0

var can_be_grabbed: bool = true
var is_dragging: bool = false
var is_down: bool = false

var start_rope_scale: Vector3

func _ready() -> void:
	start_pos = global_position
	rest_pos = start_pos
	target_pos = start_pos
	
	start_rope_scale = rope.scale

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("Interact"):
		is_dragging = false
		SignalBus.unlock_camera.emit(true)
		
		if not is_down and global_position.y < start_pos.y + down_pos * 0.75:
			is_down = true
			rest_pos.y = global_position.y + tug_dist
			
		elif is_down and global_position.y < rest_pos.y - tug_dist:
			is_down = false
			rest_pos = start_pos
			
		target_pos = rest_pos

	if event is InputEventMouseMotion and is_dragging:
		var min_pos
		if is_down:
			min_pos = rest_pos.y - tug_dist * 1.2
		else:
			min_pos = start_pos.y + down_pos
		
		target_pos.y = clamp(target_pos.y - event.relative.y * 0.005, min_pos, rest_pos.y)
	
func _on_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event.is_action_pressed("Interact") and can_be_grabbed:
		is_dragging = true
		SignalBus.lock_camera.emit(true)

func _process(delta: float) -> void:
	var target_speed := (target_pos - global_position) * smoothing
	current_speed = lerpf(current_speed, target_speed.y, delta * smoothing)
	global_position.y += current_speed * delta
	
	rope.scale.z = rope.global_position.distance_to(rope_anchor_point.global_position)
	rope.look_at(rope_anchor_point.global_position, Vector3.FORWARD)
