extends StaticBody3D
class_name WaterTank

@export var water_valve: Valve

@export_group("Water Management")
@export var max_water: float = 100
@export var fill_time: float = 5
@export var drain_time: float = 20

@export_group("Water Multiplier")
@export var min_boost_percentage: float = 0.5
@export var max_boost_percentage: float = 0.25
@export var max_pressure_multi: float = 1.25

var fill_rate: float
var drain_rate: float
var filling: bool = false
var draining: bool = false
var manual_draining: bool = false

var current_water: float = 0.0
var water_percent: float
var pressure_multi: float

func _ready() -> void:
	SignalBus.consume_water.connect(_consume_water)
	SignalBus.furnace_ignited.connect(_furnace_ignited)
	
	fill_rate = max_water / fill_time
	drain_rate = max_water / drain_time
	
	current_water = max_water
	_update_water()
	
	water_valve.valve_toggled.connect(
		func(active: bool, is_draining: bool):
			if active:
				filling = not is_draining
				manual_draining = is_draining
			else:
				filling = false
				manual_draining = false
	)

func _furnace_ignited(_heat: float, _pressure: float, duration: float, _combo_name: String) -> void:
	draining = true
	

func _update_water():
	water_percent = current_water / max_water
	if current_water <= 0.0:
		pressure_multi = 0.0
	else:
		var base_pressure_multi: float = remap(water_percent, min_boost_percentage, max_boost_percentage, 1.0, max_pressure_multi)
		
		pressure_multi = clamp(base_pressure_multi, 1.0, max_pressure_multi)
	var water_amount = remap(current_water, 0.0, max_water, 0.0, 1.0)
	SignalBus.update_water_multi.emit(pressure_multi, water_amount)
	
	$Label2.text = "Current water: %s \nPressure multi: %s \nFilling: %s" % \
	[roundi(current_water), snappedf(pressure_multi, 0.01), filling]

func _consume_water(amount: float) -> void:
	current_water = clamp(current_water - amount, 0.0, max_water)
	if not filling:
		_update_water()

func _physics_process(delta: float) -> void:
	if filling:
		current_water = clamp(current_water + fill_rate * delta, 0.0, max_water)
	
	if manual_draining:
		current_water = clamp(current_water - fill_rate * delta, 0.0, max_water)
	
	if draining:
		current_water = clamp(current_water - drain_rate * delta, 0.0, max_water)
	_update_water()
