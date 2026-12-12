extends Node

const SHOP_SCENE: PackedScene = preload("uid://c27k8v1uj427g")

func _ready() -> void:
	SignalBus.round_cleared.connect(_round_manager)

func _round_manager():
	
	
	print("should be called")
	var shop: ShopUI = SHOP_SCENE.instantiate()
	add_child(shop)
	shop._show_shop()
