extends Resource
class_name FuelInput

enum FuelState {SOLID, GAS, LIQUID}

const STATE_MULTIPLIER: Dictionary[FuelState, float] = {
	FuelState.SOLID: 1.0,
	FuelState.LIQUID: 1.25,
	FuelState.GAS: 1.75
}

@export var fuel_name: String
@export var description: String

@export var state: FuelState
@export var cost: float
@export var burn_duration: float

@export var base_heat: float
@export var pressure_bonus: float
@export var bonus_pressure_multi: float

var total_multi: float:
	get:
		return STATE_MULTIPLIER[state] + bonus_pressure_multi
