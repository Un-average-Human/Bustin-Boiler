extends StaticBody3D

@export var tug_dist: float = 0.25
@export var down_pos: float = -1.5
@export var visuals: Node3D
@export var smoothing: float = 12.0

var start_pos: Vector3
var target_pos: Vector3
var rest_pos: Vector3

var current_speed: float = 0.0

var can_be_grabbed: bool = true
var is_dragging: bool = false
var toggled: bool = false

func _ready() -> void:
	if visuals:
		start_pos = global_position
		rest_pos = start_pos
		target_pos = start_pos

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("Interact"):
		is_dragging = false
		target_pos = rest_pos
		SignalBus.unlock_camera.emit()

	if event is InputEventMouseMotion and is_dragging:
		target_pos.y = clamp(target_pos.y - event.relative.y * 0.005, rest_pos.y - tug_dist, rest_pos.y)

func _on_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event.is_action_pressed("Interact") and can_be_grabbed:
		is_dragging = true
		SignalBus.lock_camera.emit()

func _process(delta: float) -> void:
	var target_speed := (target_pos - global_position) * smoothing
	current_speed = lerpf(current_speed, target_speed.y, delta * smoothing)
	global_position.y += current_speed * delta
	
	if is_dragging and global_position.y <= rest_pos.y - tug_dist * 0.9:
		print("mic down")
		target_pos = rest_pos
		toggled = !toggled
		is_dragging = false
		can_be_grabbed = false
		
	if not can_be_grabbed and global_position.y >= rest_pos.y - tug_dist * 0.1:
		print("down you go")
		if toggled:
			rest_pos.y = start_pos.y + down_pos
		else:
			rest_pos.y = start_pos.y
		
		target_pos = rest_pos
		can_be_grabbed = true
