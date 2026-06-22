extends Area3D

@export var type: String

@onready var interaction_sphere: CollisionShape3D = $InteractionSphere

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("collectibles")
	if type != null :
		if type == "level_star" :
			pass

func collected() -> void :
	if get_parent() != null :
		get_parent().number_of_collectibles -= 1
		if get_parent().number_of_collectibles == 0 :
			get_parent().call("completed")
	queue_free()
