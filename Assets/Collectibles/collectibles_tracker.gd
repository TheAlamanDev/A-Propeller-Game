extends Node3D

var complete: bool = false
@export var number_of_collectibles: int 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	number_of_collectibles = get_child_count()

func completed() -> void :
	complete = true
	print("completed")
