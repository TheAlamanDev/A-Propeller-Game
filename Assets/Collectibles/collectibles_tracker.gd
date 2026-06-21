extends Node3D

@export var number_of_collectibles: int 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	number_of_collectibles = get_child_count()
