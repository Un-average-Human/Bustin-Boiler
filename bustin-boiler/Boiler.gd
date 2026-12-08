extends StaticBody3D
class_name Boiler

@export var target_steam: int = 200
var current_steam: int
var current_round: int = 1
var ignitions_left: int = 3

@export var water_per_ignition: float = 40.0

func _ready() -> void:
	SignalBus.furnace_ignited.connect(_start_boiler)

func _start_boiler(heat: float, pressure: float, combo_name: String):
	ignitions_left -= 1
	SignalBus.update_ignitions.emit(ignitions_left)
	
	var total_steam: int = roundi(heat * pressure)
	current_steam + total_steam
