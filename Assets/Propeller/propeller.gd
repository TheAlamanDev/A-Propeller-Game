extends RigidBody3D

@export var air_resistance_value: float = 0.05

var force_direction: Vector3 = Vector3(0, 0, 0)

var decay: bool = false
var increase: bool = false
var decrease: bool = false

var propulsion_intensity = 0
@export var propulsion_intensity_delta: float = 0.45
@export var decay_percentage: float = 0.99908

@onready var camera_transform: Node3D = $"../CameraHolder/Camera3D"

var to_camera: Vector3 = Vector3(0, 0, 0)
var rotation_axis: Vector3 = Vector3(0, 0, 0)

var rotation_speed: float = 1
var air_puff: bool = false

func air_resistance() -> Vector3 :
	return - (air_resistance_value) * (linear_velocity.length_squared()) * linear_velocity.normalized()

func cross_product(vector_a: Vector3, vector_b: Vector3) -> Vector3 :
	return Vector3(vector_a.y * vector_b.z - vector_a.z * vector_b.y,
				   vector_a.z * vector_b.x - vector_a.x * vector_b.z,
				   vector_a.x * vector_b.y - vector_a.y * vector_b.x)

func propulsion_force(delta: float) -> Vector3 :
	if abs(propulsion_intensity) < 0.001:
		propulsion_intensity = 0
	
	if increase :
		propulsion_intensity += propulsion_intensity_delta * delta
	elif decrease :
		propulsion_intensity -= propulsion_intensity_delta * delta
	elif decay :
		propulsion_intensity *= decay_percentage # Consider testing air resistance
	
	propulsion_intensity = clampf(propulsion_intensity, -0.6, 0.6)
	force_direction = global_transform.basis.y
	
	return propulsion_intensity * force_direction

func rotate_propeller(axis: Vector3, rotation_speed: float, delta: float) -> void :
	pass
	#constant_torque = axis
	#rotate(axis, rotation_speed * delta)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	constant_force = propulsion_force(delta)
	if air_puff :
		rotate_propeller(rotation_axis, rotation_speed, delta)
	
	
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
	
	if event.is_action_pressed("air_puff") :
		to_camera = camera_transform.global_position - global_position
		rotation_axis = cross_product(global_transform.basis.y, to_camera).normalized()
		air_puff = true
	
	if event.is_action_released("air_puff") :
		air_puff = false
