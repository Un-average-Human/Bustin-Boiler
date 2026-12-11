extends VBoxContainer
class_name FuelButton

@onready var fuel_name: Label = %FuelName
@onready var fuel_info: Label = %FuelInfo
@onready var fuel_description: Label = %FuelDescription
@onready var total_cost: Label = %TotalCost
@onready var fuel_amount: BetterSpinBox = %FuelAmount

var fuel_data: FuelInput

func _ready() -> void:
	fuel_amount.value_changed.connect(_manage_total_cost)

func set_button_up(data: FuelInput) -> void:
	fuel_data = data
	
	fuel_name.text = fuel_data.fuel_name
	fuel_description.text = fuel_data.description
	
	fuel_info.text = "Price: %s\nHeat: %s\nMultiplier: %s\nDuration: %ss"%\
		[fuel_data.price, fuel_data.base_heat, fuel_data.total_multi, fuel_data.burn_duration]
	_manage_total_cost(0.0)
	
func _manage_total_cost(new_value: float) -> void:
	total_cost.text = "$" + str(snappedf(fuel_data.price * new_value, 0.01))
