extends StaticBody3D

@export var label: Label3D

func _process(delta: float) -> void:
	label.text = "Round: %s\nSteam: %s / %s" % \
	[Globals.current_round, roundi(Globals.current_steam), Globals.target_steam]
