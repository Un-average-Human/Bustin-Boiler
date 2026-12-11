extends Control
class_name ShopUI

@export var shop_tween_duration: float = 1.0
var hidden_pos_y: float

@export var available_fuels: Array[FuelInput]
@export var fuel_button_scn: PackedScene
@export var fuel_btn_container: VBoxContainer
@export var cash_label: Label

var fuel_rows: Array[FuelButton] = []

func _ready() -> void:
	visible = false
	hidden_pos_y = get_viewport_rect().size.y
	global_position.y = hidden_pos_y
	_add_fuel_buttons()

func _add_fuel_buttons() -> void:
	for fuel in available_fuels:
		var row: FuelButton = fuel_button_scn.instantiate()
		fuel_btn_container.add_child(row)
		fuel_btn_container.move_child(row, cash_label.get_index())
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
		cash_label.text = "TOTAL: $%d   |   CASH: $%d" % [total, Globals.money]



func _show_shop():
	visible = true
	
	var tween = create_tween()
	tween.tween_property(self, "global_position:y", 0.0, shop_tween_duration)\
	.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _hide_shop():
	pass
