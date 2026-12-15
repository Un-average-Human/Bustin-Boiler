extends ScrollContainer
class_name MouseScrollContainer

@export var scroll_speed: float = 500
@export var up_area: Control
@export var down_area: Control

var scroll_dir: float

func _ready() -> void:
	for area: ColorRect in [up_area, down_area]:
		area.mouse_entered.connect(_manage_scroll_dir.bind(area, true))
		area.mouse_exited.connect(_manage_scroll_dir.bind(area, false))

func _manage_scroll_dir(area: ColorRect, entered_area: bool) -> void:
	if entered_area:
		if area == down_area:
			scroll_dir = 1.0
		elif area == up_area:
			scroll_dir = -1.0
	else:
		scroll_dir = 0.0

func _process(delta: float) -> void:
	print(scroll_dir)
	if scroll_dir != 0:
		scroll_vertical += scroll_dir * scroll_speed * delta
