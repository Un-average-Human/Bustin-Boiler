extends Node

const SHOP_SCENE: PackedScene = preload("uid://c27k8v1uj427g")
const GAME_OVER_SCENE: PackedScene = preload("uid://cd6ygrnp4gjm6")

func _ready() -> void:
	SignalBus.round_cleared.connect(_round_interval_manager)
	SignalBus.start_next_round.connect(_start_next_round)
	SignalBus.game_over.connect(_game_over)

func _round_interval_manager():
	SignalBus.lock_camera.emit()
	
	var shop: ShopUI = SHOP_SCENE.instantiate()
	get_tree().current_scene.add_child(shop)
	shop._show_shop()

func _start_next_round():
	SignalBus.unlock_camera.emit()

func _game_over(message: String):
	var game_over_menu: GameOverMenu = GAME_OVER_SCENE.instantiate()
	get_tree().current_scene.add_child(game_over_menu)
	game_over_menu.show_game_over_menu(message)
