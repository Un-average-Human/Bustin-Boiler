extends HBoxContainer
class_name BetterSpinBox

signal value_changed(new_value: float)

@export var min_value: float = 0.0
@export var max_value: float = 0.0
@export var step: float = 1.0

@export var value: float = 0.0:
	set(new_value):
		var clamped_value: float
		if max_value == 0.0:
			clamped_value = maxf(min_value, new_value)
		else:
			clamped_value = clampf(new_value, min_value, max_value)
		
		if value != clamped_value:
			value = clamped_value
			_update_label()
			value_changed.emit(value)

@onready var minus_btn: Button = %MinusButton
@onready var plus_btn: Button = %PlusButton
@onready var counting_label: Label = %CountingLabel

var can_add: bool = true:
	set(allowed):
		can_add = allowed
		if plus_btn:
			plus_btn.disabled = not can_add

func _ready() -> void:
	_update_label()
	minus_btn.pressed.connect(func(): value -= step)
	plus_btn.pressed.connect(func():
		if can_add:
			value += step
	)


func _update_label() -> void:
	if not counting_label:
		return
	if is_equal_approx(fmod(value, 1.0), 0.0):
		counting_label.text = str(int(value))
	else:
		counting_label.text = str(value)
