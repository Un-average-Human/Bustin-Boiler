extends AnimatableBody3D
class_name Lever

@export var sensitivity: float = 0.25
@export var visuals_pivot: Node3D
@export var max_rotation: float = 70.0
@export var jammed_max_rotation: float = 10.0
@export var smoothing: float = 12.0
@export var pull_sfx: AudioStreamPlayer3D

var current_max_rotation: float = jammed_max_rotation
var has_been_pulled: bool = false
var can_pull: bool = true

var is_dragging: bool = false
var target_rotation: float = 0.0
var current_speed: float = 0.0

var has_fuel: bool = false
var has_ignitions: bool = true

func _ready() -> void:
	SignalBus.update_ignitions.connect(func(ignitions_remaining: int):
		has_ignitions = ignitions_remaining > 0
		_update_lever_limit()
	)
	SignalBus.furnace_ready.connect(func(furnace_has_fuel: bool):
		has_fuel = furnace_has_fuel
		_update_lever_limit()
	)

func _update_lever_limit() -> void:
	if has_fuel and has_ignitions:
		current_max_rotation = max_rotation
	else:
		current_max_rotation = jammed_max_rotation



func _on_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event.is_action_pressed("Interact"):
		is_dragging = true
		SignalBus.lock_camera.emit(true)



func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("Interact"):
		is_dragging = false
		target_rotation = 0.0
		SignalBus.unlock_camera.emit(true)
	
	if event is InputEventMouseMotion and is_dragging:
		target_rotation = clamp(target_rotation + event.relative.y * sensitivity, 0.0, current_max_rotation)

func _process(delta: float) -> void:
	var target_speed := (target_rotation - visuals_pivot.rotation_degrees.x) * smoothing
	current_speed = lerpf(current_speed, target_speed, delta * smoothing)
	visuals_pivot.rotation_degrees.x += current_speed * delta
	
	if visuals_pivot.rotation_degrees.x >= max_rotation - 2.0 and not has_been_pulled:
		has_been_pulled = true
		if pull_sfx:
			print("Play it dammit")
			pull_sfx.play()
			
		SignalBus.lever_pulled.emit()
		
	elif visuals_pivot.rotation_degrees.x < current_max_rotation * 0.5:
		has_been_pulled = false
