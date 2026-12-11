extends StaticBody3D
class_name Furnace

@export_group("Fuels")
@export var consume_area: Area3D
@export var max_fuels: int = 3
@export var water_consumed: float = 30.0

@export_group("Animation")
@export var target_point: Marker3D
@export var fuel_tween_duration: float = 0.5

@export var furnace_door: Node3D
@export var furnace_tween_duration: float = 0.5
@export var furnace_door_target_rot: float = -110

var loaded_fuels: Array[FuelInput] = []
var fuels_loading: int = 0

var heat: float
var pressure: float
var burning: bool = false

func _ready() -> void:
	SignalBus.lever_pulled.connect(_ignite_furnace)
	consume_area.body_entered.connect(_fuel_intake)

func _fuel_intake(fuel: Node3D) -> void:
	if burning:
		return
	
	if fuel is FuelObject and not fuel.grabbed and \
	not fuel.consumed and loaded_fuels.size() + fuels_loading < max_fuels:
		fuels_loading += 1
		fuel.consumed = true
		
		var furnace_tween = create_tween()
		furnace_tween.tween_property(furnace_door, "rotation_degrees:y", furnace_door_target_rot, fuel_tween_duration)\
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		
		var fuel_tween = create_tween()
		fuel_tween.tween_property(fuel, "global_position", target_point.global_position, fuel_tween_duration)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		await fuel_tween.finished
		
		fuels_loading -= 1
		if fuels_loading == 0:
			var close_tween := create_tween()
			close_tween.tween_property(furnace_door, "rotation_degrees:y", -20.0, furnace_tween_duration)\
				.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		
		loaded_fuels.append(fuel.fuel_data)
		SignalBus.furnace_ready.emit(!loaded_fuels.is_empty())
		fuel.queue_free()

func _ignite_furnace() -> void:
	if loaded_fuels.is_empty() or burning:
		return
	
	heat = _get_combo().heat
	pressure = _get_combo().pressure
	var total_duration: float = 0.0
	
	for fuel in loaded_fuels:
		heat += fuel.base_heat
		pressure = (pressure + fuel.pressure_bonus) * fuel.total_multi
		total_duration += fuel.burn_duration
	total_duration /= loaded_fuels.size()
	
	$Label.text = "Combo Name: %s \nHeat: %.1f \nPressure: %.2f \nFuel count: %d" % \
	[_get_combo().name, heat, pressure, loaded_fuels.size()]
	
	SignalBus.furnace_ignited.emit(heat, pressure, total_duration, _get_combo().name)
	loaded_fuels.clear()
	SignalBus.furnace_ready.emit(false)
	SignalBus.consume_water.emit(water_consumed)
	
	burning = true
	await get_tree().create_timer(total_duration).timeout
	burning = false

func _get_combo() -> Dictionary:
	var best: int = 0
	var total_heat: float = 0.0
	
	for fuel in loaded_fuels:
		total_heat += fuel.base_heat
		var count: int = loaded_fuels.count(fuel)
		if count > best:
			best = count
			
	if loaded_fuels.size() > 1:
		match best:
			3:
				return {"name": "OVERLOAD", "heat": total_heat * 1.75, "pressure": 1.15}
			2:
				return {"name": "Hot Burn", "heat": total_heat * 1.5, "pressure": 1.05}
			_:
				return {"name": "Mixed", "heat": total_heat * 1.25, "pressure": 1.0}
	else:
		return {"name": "Lazy Flame", "heat": total_heat * 1.0, "pressure": 1.0}

func _physics_process(_delta: float) -> void:
	if burning:
		return
	for body in consume_area.get_overlapping_bodies():
		_fuel_intake(body)
