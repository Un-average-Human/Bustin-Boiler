extends StaticBody3D
class_name FuelChute

@export var target_point: Marker3D

func _ready() -> void:
	SignalBus.spawn_fuel

func _spawn_fuels(fuels_to_spawn: Dictionary[FuelInput, int]) -> void:
	pass
