extends Node3D

@export var object_followed: Node3D

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position = object_followed.position
