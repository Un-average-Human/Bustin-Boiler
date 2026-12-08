extends StaticBody3D
class_name WaterTank

@export var water_valve: Valve

@export var max_water: float = 100
@export var fill_time: float = 5

var fill_rate: float
var filling: bool = false

func _ready() -> void:
	water_valve.valve_toggled


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
