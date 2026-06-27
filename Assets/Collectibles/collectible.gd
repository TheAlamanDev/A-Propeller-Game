extends Area3D

@export var type: String

@onready var interaction_sphere: CollisionShape3D = $InteractionSphere
@onready var level: Node3D = $"../.."

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("collectibles")

func collected() -> void :
	if get_parent() != null :
		level.collectibles_collected += 1
		if get_parent().number_of_collectibles == level.collectibles_collected :
			get_parent().call("completed")
	queue_free()
