extends StaticBody3D
class_name Furnace

@export var consume_area: Area3D

@export var target_point: Marker3D
@export var tween_duration: float = 0.5

@export var max_fuels: int = 3
@export var water_consumed: float = 15.0

var loaded_fuels: Array[FuelInput] = []
var fuels_loading: int = 0

var heat: float
var pressure: float

var burning: bool = false
var burn_timer: float = 0.0

func _ready() -> void:
	SignalBus.lever_pulled.connect(_ignite_furnace)
	consume_area.body_entered.connect(_fuel_intake)

func _fuel_intake(fuel: Node3D):
	if burning:
		return
	
	if fuel is FuelObject and not fuel.grabbed and \
	not fuel.consumed and loaded_fuels.size() + fuels_loading < max_fuels:
		fuels_loading += 1
		fuel.consumed = true
		
		var tween = create_tween()
		tween.tween_property(fuel, "global_position", target_point.global_position, tween_duration)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		await tween.finished
		
		fuels_loading -= 1
		loaded_fuels.append(fuel.fuel_data)
		SignalBus.furnace_ready.emit(!loaded_fuels.is_empty())
		fuel.queue_free()

func _ignite_furnace():
	if loaded_fuels.is_empty():
		return
	
	heat = _get_combo().heat
	pressure = _get_combo().pressure
	var total_duration: float = 0.0
	
	for fuel in loaded_fuels:
		heat += fuel.base_heat
		pressure = (pressure + fuel.pressure_bonus) * fuel.total_multi
		total_duration += fuel.burn_duration
	total_duration /= loaded_fuels.size()
	
	$Label.text = "Combo Name: %s \nHeat: %s \nPressure: %s \n Fuel count: %s \n" % \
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
	for fuel in loaded_fuels:
		var count: int = loaded_fuels.count(fuel)
		if count > best:
			best = count
	if loaded_fuels.size() > 1:
		match best:
			3:
				return {"name": "OVERLOAD", "heat": 25.0, "pressure": 1.75}
			2:
				return {"name": "Hot Burn", "heat": 15, "pressure": 1.25}
			_:
				return {"name": "Mixed", "heat": 7.5, "pressure": 1.0}
	else:
		return {"name": "Lazy Flame", "heat": 5.0, "pressure": 1.0}

func _physics_process(delta: float) -> void:
	for body in consume_area.get_overlapping_bodies():
		_fuel_intake(body)
