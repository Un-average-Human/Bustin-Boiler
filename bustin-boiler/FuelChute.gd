extends StaticBody3D
class_name FuelChute

@export var target_point: Marker3D
@export var fuel_object_scene: PackedScene
@export var spawn_delay: float = 0.2
@export var parent_node: Node

func _ready() -> void:
	SignalBus.spawn_fuel.connect(_spawn_fuels)

func _spawn_fuels(fuels_to_spawn: Dictionary[FuelInput, int]) -> void:
	for fuel_data in fuels_to_spawn.keys():
		var quantity = fuels_to_spawn[fuel_data]
		
		for fuels in quantity:
			var fuel = fuel_object_scene.instantiate() as FuelObject
			fuel.fuel_data = fuel_data
			parent_node.add_child(fuel)
			fuel.global_position = target_point.global_position
			
			await get_tree().create_timer(spawn_delay).timeout
