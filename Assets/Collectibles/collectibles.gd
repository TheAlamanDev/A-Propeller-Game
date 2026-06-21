extends Node3D

var number_of_collectibles: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	number_of_collectibles = get_child_count()

func _on_area_3d_body_entered(body: Node3D) -> void:
	number_of_collectibles -= 1
	print("Collected")
	#body.visible = false
