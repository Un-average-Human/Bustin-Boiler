extends RigidBody3D
class_name FuelObject

@export var fuel_data: FuelInput
@export var mesh_instance: MeshInstance3D
@export var collision_shape: CollisionShape3D
@export var drag_height: float = 0.5

var consumed: bool = false
var grabbed: bool = false
var camera: Camera3D

func _ready() -> void:
	mesh_instance.set_mesh(fuel_data.fuel_mesh)
	collision_shape.set_shape(fuel_data.fuel_mesh.create_convex_shape())

func _on_input_event(interacting_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event.is_action_pressed("Grab") and roundi(interacting_camera.rotation_degrees.y) == 140:
		grabbed = true
		sleeping = false
		camera = interacting_camera
		SignalBus.lock_camera.emit()

func _unhandled_input(event: InputEvent) -> void:
	if grabbed and event.is_action_released("Grab"):
		grabbed = false
		SignalBus.unlock_camera.emit()
		linear_velocity = Vector3.ZERO

func _physics_process(_delta: float) -> void:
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
