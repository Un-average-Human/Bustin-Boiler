extends RigidBody3D
class_name FuelObject

@export var fuel_data: FuelInput

var consumed: bool = false
var grabbed: bool = false
var camera: Camera3D
var base_height: float
var drag_height: float

func _ready() -> void:
	base_height = global_position.y

func _on_input_event(interacting_camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event.is_action_pressed("Grab") and roundi(interacting_camera.rotation_degrees.y) == 140:
		grabbed = true
		camera = interacting_camera
		drag_height = base_height + 0.5
		SignalBus.lock_camera.emit(true)

func _unhandled_input(event: InputEvent) -> void:
	if grabbed and event.is_action_released("Grab"):
		grabbed = false
		SignalBus.lock_camera.emit(false)
		linear_velocity = Vector3.ZERO

func _physics_process(delta: float) -> void:
	if not grabbed or consumed:
		return
	
	var mouse_pos = get_viewport().get_mouse_position()
	
	var screen_size = get_viewport().get_visible_rect().size
	mouse_pos.x = clamp(mouse_pos.x, screen_size.x * 0.1, screen_size.x * 0.7)
	mouse_pos.y = clamp(mouse_pos.y, screen_size.y * 0.25, screen_size.y * 0.75)
	
	var ray_origin: Vector3 = camera.project_ray_origin(mouse_pos)
	var ray_normal: Vector3 = camera.project_ray_normal(mouse_pos)
	
	var plane = Plane(Vector3.UP, drag_height)
	var intersection = plane.intersects_ray(ray_origin, ray_normal)
	
	if intersection:
		linear_velocity = (intersection - global_position) * 15.0
