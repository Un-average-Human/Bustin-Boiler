extends StaticBody3D
class_name Boiler

@export var target_steam: int = 200
@export var target_multiplier: float = 2.0

@export var release_valve: Valve
@export var max_ignitions: int = 3

var current_steam: int = 0
var current_round: int = 1
var ignitions_left: int = 3
var water_multi: float = 1.0

func _ready() -> void:
	ignitions_left = max_ignitions
	SignalBus.furnace_ignited.connect(_start_boiler)
	SignalBus.update_water_multi.connect(func(multi: float): water_multi = multi)
	SignalBus.update_ignitions.emit(ignitions_left)

func _start_boiler(heat: float, pressure: float, duration: float, combo_name: String):
	print("boiler started")
	ignitions_left -= 1
	SignalBus.update_ignitions.emit(ignitions_left)
	
	var total_steam: int = roundi(heat * (pressure * water_multi))
	current_steam += total_steam
	
	print(total_steam)
	
	if current_steam >= target_steam:
		_advance_round()
	

func _advance_round():
	Globals.money += 6 + (current_round * 2) + ignitions_left
	current_round += 1
	current_steam = 0
	target_steam *= target_multiplier
	ignitions_left = max_ignitions
	
	SignalBus.update_ignitions.emit(ignitions_left)

func _physics_process(delta: float) -> void:
	$Label3.text = "Round: %d\nSteam: %d / %d\nIgnitions: %d" % \
	[current_round, current_steam, target_steam, ignitions_left]
