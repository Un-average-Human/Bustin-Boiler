extends StaticBody3D
class_name Valve

@export var valve_mesh: Node3D
@export var max_spin_speed: float = 360.0
@export var smoothing: float = 12.0

var current_speed: float = 0.0
var grabbed: bool = false
var is_spinning: bool = false

signal valve_toggled(toggled: bool)

func _on_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event.is_action_pressed("Interact"):
		grabbed = true

func _unhandled_input(event: InputEvent) -> void:
	if grabbed and event.is_action_released("Interact"):
		grabbed = false

func _process(delta: float) -> void:
	var target_speed := max_spin_speed if grabbed else 0.0
	current_speed = lerpf(current_speed, target_speed, delta * smoothing)
	
	if current_speed > 0.5:
		valve_mesh.rotation_degrees.z -= current_speed * delta
		if not is_spinning:
			is_spinning = true
			valve_toggled.emit(true)
	elif is_spinning:
		is_spinning = false
		valve_toggled.emit(false)
