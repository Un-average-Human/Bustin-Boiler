extends Node

##Target steam for the first round. Is multiplied by the target multiplier every round.
@export var base_target_steam: int = 100
var target_steam: int = base_target_steam
var current_steam: float = 0.0

var money: float = 5.0
var current_round: int = 1

func _ready() -> void:
	SignalBus.game_over.connect(func(_message: String):
		target_steam = base_target_steam
		current_steam = 0.0
		money = 5.0
		current_round = 1)
