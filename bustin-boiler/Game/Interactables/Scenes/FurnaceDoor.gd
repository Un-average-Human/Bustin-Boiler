extends Node3D

@export var consume_area: Area3D
@export var open_angle: float = -110
@export var closed_angle: float = -20
@export var tween_duration: float = 0.5

var is_open: bool = false

func _physics_process(delta: float) -> void:
	var has_fuel: bool = false
	for body in consume_area.get_overlapping_bodies():
		if body is FuelObject:
			has_fuel = true
		
	if has_fuel and not is_open:
		_open_door()
	elif not has_fuel and is_open:
		_close_door()

func _open_door():
	is_open = true
	var opening_tween = create_tween()
	opening_tween.tween_property(self, "rotation_degrees:y", open_angle, tween_duration)\
	.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _close_door():
	is_open = false
	var closing_tween = create_tween()
	closing_tween.tween_property(self, "rotation_degrees:y", closed_angle, tween_duration)\
	.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
