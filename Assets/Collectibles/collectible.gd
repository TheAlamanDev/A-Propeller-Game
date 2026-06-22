extends Area3D

var type: String

@onready var interaction_sphere: CollisionShape3D = $InteractionSphere

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	type = "level"
	add_to_group("collectibles")

func collected() -> void :
	if get_parent() != null :
		get_parent().number_of_collectibles -= 1
		if get_parent().number_of_collectibles == 0 :
			get_parent().call("completed")
	queue_free()
