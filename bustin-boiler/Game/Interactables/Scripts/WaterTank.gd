extends StaticBody3D
class_name WaterTank

@export_group("Physical")
@export var water_valve: Valve

@export var gauge_pointer: Node3D
@export var pointer_max_rot: float = -110
@export var pointer_min_rot: float = 110
@export var visual_smooth_speed: float = 8.0

@export var water_tank_storage: MeshInstance3D
var liquid_material: ShaderMaterial

@export_group("Water Management")
@export var max_water: float = 100
@export var fill_time: float = 5
@export var drain_time: float = 40

@export_group("Water Multiplier")
@export var min_boost_percentage: float = 0.5
@export var max_boost_percentage: float = 0.35
@export var max_pressure_multi: float = 1.25

var fill_rate: float
var drain_rate: float
var filling: bool = false
var draining: bool = false
var manual_draining: bool = false

var current_water: float = 0.0
var water_percent: float = 1.0
var display_water_percent: float = 1.0
var pressure_multi: float

func _ready() -> void:
	liquid_material = water_tank_storage.get_active_material(0) as ShaderMaterial
	
	SignalBus.consume_water.connect(_consume_water)
	SignalBus.furnace_ignited.connect(_furnace_ignited)
	SignalBus.round_cleared.connect(_round_cleared)
	
	fill_rate = max_water / fill_time
	drain_rate = max_water / drain_time
	
	current_water = max_water
	water_percent = 1.0
	display_water_percent = 1.0
	_update_water()
	
	water_valve.valve_toggled.connect(
		func(active: bool, is_draining: bool):
			if active:
				filling = not is_draining
				manual_draining = is_draining
			else:
				filling = false
				manual_draining = false)



func _furnace_ignited(_heat: float, _pressure: float, duration: float, _combo_name: String) -> void:
	draining = true
	await get_tree().create_timer(duration).timeout
	draining = false

func _update_water() -> void:
	water_percent = current_water / max_water
	if current_water <= 0.0:
		pressure_multi = 0.0
	else:
		var base_pressure_multi: float = remap(water_percent, min_boost_percentage, max_boost_percentage, 1.0, max_pressure_multi)
		pressure_multi = clamp(base_pressure_multi, 1.0, max_pressure_multi)
	
	var water_amount: float = remap(current_water, 0.0, max_water, 0.0, 1.0)
	SignalBus.update_water_multi.emit(pressure_multi, water_amount)
	
	$Label2.text = "Current water: %s \nPressure multi: %s \nFilling: %s" % \
	[roundi(current_water), snappedf(pressure_multi, 0.01), filling]

func _consume_water(amount: float) -> void:
	current_water = clamp(current_water - amount, 0.0, max_water)
	_update_water()



func _process(delta: float) -> void:
	display_water_percent = lerpf(display_water_percent, water_percent, visual_smooth_speed * delta)
	
	var water_remap: float = remap(display_water_percent, 0.0, 1.0, -1.0, 1.0)
	gauge_pointer.rotation_degrees.x = remap(display_water_percent, 0.0, 1.0, pointer_min_rot, pointer_max_rot)
	
	if liquid_material:
		liquid_material.set_shader_parameter("_FillLevel", water_remap)

func _physics_process(delta: float) -> void:
	if filling:
		current_water = clamp(current_water + fill_rate * delta, 0.0, max_water)
	
	if manual_draining:
		current_water = clamp(current_water - fill_rate * delta, 0.0, max_water)
	
	if draining:
		current_water = clamp(current_water - drain_rate * delta, 0.0, max_water)
	_update_water()



func _round_cleared() -> void:
	draining = false
