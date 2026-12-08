extends StaticBody3D
class_name Valve

@export var valve_mesh: Node3D
@export var max_spin_speed: float = 360.0
@export var smoothing: float = 12.0
@export var can_reverse: bool = false

var current_speed: float = 0.0
var grabbed: bool = false
var is_spinning: bool = false
var reverse: bool = false

signal valve_toggled(toggled: bool, draining: bool)

func _on_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event.is_action_pressed("OpenValve"):
		is_spinning = false
		grabbed = true
		reverse = false
		SignalBus.lock_camera.emit(true)
		
	elif can_reverse and event.is_action_pressed("CloseValve"):
		is_spinning = false
		grabbed = true
		reverse = true
		SignalBus.lock_camera.emit(true)

func _unhandled_input(event: InputEvent) -> void:
	if grabbed and event.is_action_released("OpenValve") or can_reverse and event.is_action_released("CloseValve"):
		if Input.is_action_pressed("OpenValve"):
			reverse = false
		elif can_reverse and Input.is_action_pressed("CloseValve"):
			reverse = true
		else:
			SignalBus.lock_camera.emit(false)
			grabbed = false

func _process(delta: float) -> void:
	if grabbed:
		current_speed = max_spin_speed
	else:
		current_speed = 0.0
	
	if current_speed > 0.5:
		if not reverse:
			valve_mesh.rotation_degrees.z -= current_speed * delta
		else:
			valve_mesh.rotation_degrees.z += current_speed * delta
		if not is_spinning:
			is_spinning = true
			valve_toggled.emit(true, reverse)
	elif is_spinning:
		is_spinning = false
		valve_toggled.emit(false, reverse)
