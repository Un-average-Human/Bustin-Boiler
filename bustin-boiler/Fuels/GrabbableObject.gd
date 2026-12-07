extends RigidBody3D
class_name GrabbableObject

var grabbed: bool = false
var camera: Camera3D
var drag_height: float

func _on_input_event(interacting_camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event.is_action_pressed("Grab"):
		grabbed = true
		camera = interacting_camera
		drag_height = global_position.y + 0.5
		print(camera.name)

func _unhandled_input(event: InputEvent) -> void:
	if grabbed and event.is_action_released("Grab"):
		grabbed = false

func _physics_process(delta: float) -> void:
	if not grabbed:
		return
	
	var mouse_pos = get_viewport().get_mouse_position()
	
	var screen_height = get_viewport().get_visible_rect().size.y
	mouse_pos.y = clamp(mouse_pos.y, screen_height * 0.25, screen_height * 0.75)
	
	var ray_origin: Vector3 = camera.project_ray_origin(mouse_pos)
	var ray_normal: Vector3 = camera.project_ray_normal(mouse_pos)
	
	var plane = Plane(Vector3.UP, drag_height)
	var intersection = plane.intersects_ray(ray_origin, ray_normal)
	
	if intersection:
		linear_velocity = (intersection - global_position) * 15.0
