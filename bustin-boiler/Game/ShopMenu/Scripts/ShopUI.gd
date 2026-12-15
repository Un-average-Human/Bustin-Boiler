extends Control
class_name ShopUI

@export var shop_tween_duration: float = 1.0

@export var available_fuels: Array[FuelInput]
@export var fuel_button_scn: PackedScene

@export var paper: PanelContainer
@export var fuel_btn_container: VBoxContainer
@export var cash_label: Label
@export var total_label: Label
@export var order_btn: Button

var fuel_rows: Array[FuelButton] = []

func _ready() -> void:
	visible = false
	global_position.y = _get_hidden_y()
	
	_add_fuel_buttons()
	_show_shop()
	
	order_btn.pressed.connect(_order)

func _add_fuel_buttons() -> void:
	for fuel in available_fuels:
		var row: FuelButton = fuel_button_scn.instantiate()
		fuel_btn_container.add_child(row)
		fuel_btn_container.move_child(row, total_label.get_index() - 1)
		row.set_button_up(fuel)
		
		row.fuel_amount.value_changed.connect(func(_v): _reload_prices())
		fuel_rows.append(row)
		
	_reload_prices()

func _get_total_cost() -> int:
	var total: int = 0
	for row in fuel_rows:
		total += int(row.fuel_amount.value) * row.fuel_data.price
	return total

func _reload_prices() -> void:
	var total: int = _get_total_cost()
	var remaining: int = Globals.money - total
	
	for row in fuel_rows:
		row.fuel_amount.can_add = remaining >= row.fuel_data.price
	if cash_label:
		cash_label.text = "CASH: $%.2f" % [Globals.money]
		total_label.text = "TOTAL: $%.2f" % [total]

func _order() -> void:
	var total: int = _get_total_cost()
	if total > Globals.money:
		return
	
	Globals.money -= total
	order_btn.disabled = true
	
	var ordered_fuels: Dictionary[FuelInput, int] = {}
	for row in fuel_rows:
		var count: int = int(row.fuel_amount.value)
		if count > 0:
			ordered_fuels[row.fuel_data] = count
	
	SignalBus.start_next_round.emit()
	_hide_shop(ordered_fuels)

func _show_shop() -> void:
	visible = true
	
	var tween = create_tween()
	tween.tween_property(self, "global_position:y", 0.0, shop_tween_duration)\
	.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _hide_shop(ordered_fuels: Dictionary[FuelInput, int]) -> void:
	var tween = create_tween()
	tween.tween_property(self, "global_position:y", _get_hidden_y(), shop_tween_duration)\
	.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	
	tween.tween_callback(func():
		visible = false
		if not ordered_fuels.is_empty():
			SignalBus.spawn_fuel.emit(ordered_fuels)
		queue_free())

func _get_hidden_y() -> float:
	return maxf(get_viewport_rect().size.y, paper.size.y) + 50
