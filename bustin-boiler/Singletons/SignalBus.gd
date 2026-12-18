extends Node

signal lock_camera(capture: bool)
signal unlock_camera(capture: bool)

signal lever_pulled

signal furnace_ignited(heat: float, pressure: float, duration: float, combo_name: String)
signal update_ignitions(stokes_remaining: int)
signal furnace_ready(has_fuel: bool)

signal consume_water(amount: float)
signal update_water_multi(multi: float)

signal spawn_fuel(fuel_list: Dictionary[FuelInput, int])

signal round_cleared
signal start_next_round
signal game_over(message: String)
