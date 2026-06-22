extends Area3D

@export var wind_strength: float = 9.8
@export var wind_speed: float = 6

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("currents")
	gravity = wind_strength
	gravity_direction = global_transform.basis.y
	print(gravity)

func get_wind_speed() -> float :
	return wind_speed
