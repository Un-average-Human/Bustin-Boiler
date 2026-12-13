extends Node

##Target steam for the first round. Is multiplied by the target multiplier every round.
@export var target_steam: int = 100
var current_steam: float = 0.0

var money: float = 5.0
var current_round: int = 1
