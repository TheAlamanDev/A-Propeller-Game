extends RigidBody3D

@export var air_resistance_value: float = 0.05

var force_direction: Vector3 = Vector3(0, 0, 0)

var decay: bool = false
var increase: bool = false
var decrease: bool = false
var propulsion_intensity = 0
@export var propulsion_intensity_delta = 0.45
@export var decay_percentage = 0.99908

func air_resistance() -> Vector3 :
	return - (air_resistance_value) * (linear_velocity.length_squared()) * linear_velocity.normalized()

func propulsion_force(delta: float) -> Vector3 :
	if abs(propulsion_intensity) < 0.001:
		propulsion_intensity = 0
	if increase :
		propulsion_intensity += propulsion_intensity_delta * delta
	elif decrease :
		propulsion_intensity -= propulsion_intensity_delta * delta
	elif decay :
		propulsion_intensity *= decay_percentage
	propulsion_intensity = clampf(propulsion_intensity, -0.6, 0.6)
	force_direction = global_transform.basis.y
	return propulsion_intensity * force_direction

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	force_direction = global_transform.basis.y


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	constant_force = propulsion_force(delta)
	print(constant_force)
	#print(constant_force)
	
func _input(event: InputEvent) -> void:
	# Propell forward
	if event.is_action_pressed("propell_forward") :
		decay = false
		increase = true
	if event.is_action_released("propell_forward") :
		decay = true
		increase = false
	
	# Propell backward
	if event.is_action_pressed("propell_backward") :
		decay = false
		decrease = true
	if event.is_action_released("propell_backward") :
		decay = true
		decrease = false
