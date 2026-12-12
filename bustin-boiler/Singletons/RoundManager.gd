extends Node

const SHOP_SCENE: PackedScene = preload("uid://c27k8v1uj427g")

func _ready() -> void:
	SignalBus.round_cleared.connect(_round_interval_manager)
	SignalBus.start_next_round.connect(_start_next_round)

func _round_interval_manager():
	SignalBus.lock_camera.emit()
	
	print("should be called")
	var shop: ShopUI = SHOP_SCENE.instantiate()
	add_child(shop)
	shop._show_shop()

func _start_next_round():
	SignalBus.unlock_camera.emit()
