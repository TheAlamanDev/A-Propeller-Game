extends RigidBody3D

# Propeller control
@export var control_enabled: bool = false

# Animation section
@onready var animation_player: AnimationPlayer = $PropellerShape/AnimationPlayer
@onready var trail: CPUParticles3D = $Trail
var decrease_animation_speed: bool = false
@onready var audio_stream_player_3d: AudioStreamPlayer3D = $AudioStreamPlayer3D

# Propulsion section
var force_direction: Vector3 = Vector3.ZERO

var decay: bool = true
var increase: bool = false
var decrease: bool = false

var propulsion_intensity = 0
@export var max_propulsion_intensity: float = 0.6
@export var propulsion_intensity_delta: float = 0.45
@export var decay_percentage: float = 0.99908

var target_angle: float = 0

# Torque section
var air_puff: bool = false
var angular_decay: bool = true

var air_puff_torque_intensity = 0
@export var max_air_puff_torque_intensity: float = 0.1
@export var air_puff_torque_intensity_delta: float = 0.4
@export var torque_decay_percentage: float = 0.995

@onready var camera_transform: Node3D = $"../CameraHolder/Camera3D"

var to_camera: Vector3 = Vector3.ZERO
var rotation_axis: Vector3 = Vector3.ZERO

var current_wind_speed: float = 0

# Clamp section
@export var max_velocity: float = 10

func end_of_level(reparent: Node3D) :
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	constant_force = Vector3.ZERO
	constant_torque = Vector3.ZERO
	gravity_scale = 0
	control_disable()
	position = reparent.global_position
	rotation = reparent.global_rotation
	gravity_scale = 0
	animation_player.speed_scale = 1
	audio_stream_player_3d.volume_db = -10
	audio_stream_player_3d.pitch_scale = 1

func propeller_audio() -> void :
	audio_stream_player_3d.volume_db = -50 + 150 * abs(propulsion_intensity) / 2.0
	audio_stream_player_3d.pitch_scale = clampf(10 * abs(propulsion_intensity) / 4.0, 0.4, 1.6)

func set_trail() :
	trail.emitting = true
	if abs(propulsion_intensity) < 0.1 :
		trail.emitting = false
	elif propulsion_intensity > 0 :
		trail.direction = Vector3(0, -1, 0)
	else :
		trail.direction = Vector3(0, 1, 0)
		

func control_enable() -> void:
	control_enabled = true

func control_disable() -> void:
	control_enabled = false

func positive_angle_less_than_90(angle) -> float :
	# Angle must be positive, my code ensures that but be careful
	if angle > deg_to_rad(90) :
		return deg_to_rad(180) - angle
	else :
		return angle

func cross_product(vector_a: Vector3, vector_b: Vector3) -> Vector3 :
	return Vector3(vector_a.y * vector_b.z - vector_a.z * vector_b.y,
				   vector_a.z * vector_b.x - vector_a.x * vector_b.z,
				   vector_a.x * vector_b.y - vector_a.y * vector_b.x)

func propulsion_force(delta: float, FPSCorrection: int) -> Vector3 :
	if abs(propulsion_intensity) < 0.001:
		propulsion_intensity = 0
	
	if increase :
		if !air_puff :
			for iteration in FPSCorrection :
				angular_velocity *= torque_decay_percentage
		propulsion_intensity += propulsion_intensity_delta * delta
	elif decrease :
		if !air_puff :
			for iteration in FPSCorrection :
				angular_velocity *= torque_decay_percentage
		propulsion_intensity -= propulsion_intensity_delta * delta
	elif decay :
		for iteration in FPSCorrection :
			propulsion_intensity *= decay_percentage # Consider testing air resistance
	
	propulsion_intensity = clampf(propulsion_intensity, -max_propulsion_intensity, max_propulsion_intensity)
	force_direction = global_transform.basis.y
	
	return propulsion_intensity * force_direction

func air_puff_torque(delta: float, FPSCorrection: int) -> Vector3 :
	if air_puff_torque_intensity < 0.0001:
		air_puff_torque_intensity = 0
		#angular_velocity = Vector3.ZERO
	
	if air_puff :
		to_camera = camera_transform.global_position - global_position
		
		target_angle = to_camera.angle_to(global_transform.basis.y)
		
		if min(target_angle, deg_to_rad(180) - target_angle) < deg_to_rad(20) :
			#air_puff_torque_intensity *= torque_decay_percentage
			for iteration in FPSCorrection :
				angular_velocity *= torque_decay_percentage
		else :
			
			air_puff_torque_intensity += air_puff_torque_intensity_delta * delta
			
			if  target_angle > deg_to_rad(90):
				target_angle = deg_to_rad(180) - target_angle
				rotation_axis = cross_product(global_transform.basis.y, - to_camera).normalized()
			else :
				rotation_axis = cross_product(global_transform.basis.y, to_camera).normalized()
	else :
		for iteration in FPSCorrection :
			air_puff_torque_intensity *= torque_decay_percentage
		
		if angular_decay :
			#print("ANGULAR DECAY")
			for iteration in FPSCorrection :
				angular_velocity *= torque_decay_percentage
		#angular_velocity -= 0.01 * angular_velocity
		#rotation_axis = Vector3.ZERO
	
	
	
	air_puff_torque_intensity = clampf(air_puff_torque_intensity, 0, max_air_puff_torque_intensity)
	#print(str(angular_velocity) + " | " + str(constant_torque) + " | " + str(constant_force) + " | " + str(linear_velocity))

	return air_puff_torque_intensity * rotation_axis

func free_fall_alignment_torque(delta: float) -> Vector3 :
	print(delta)
	var realignment_factor: float = 0.25 # For testing smaller objects I was using 0.01
	if decay :
		realignment_factor = 1 # For testing smaller objects I was using 0.015
	if min(Vector3.UP.angle_to(global_transform.basis.y), Vector3.UP.angle_to(-global_transform.basis.y)) > deg_to_rad(0.5) && !air_puff:
		if  Vector3.UP.angle_to(global_transform.basis.y) > deg_to_rad(90):
			return 150 * delta * realignment_factor * cross_product(Vector3.UP, global_transform.basis.y).normalized()
		else : # I can see this delta section causing weird physics interactions but that is totally fine
			return 150 * delta * realignment_factor * cross_product(Vector3.UP, - global_transform.basis.y).normalized()
	else :
		#print("ZERO")
		return Vector3.ZERO

func animation() -> void :
	if (!decrease_animation_speed || !decay) && control_enabled:
		animation_player.speed_scale = 1.5 * (propulsion_intensity / 0.6)
	else :
		if abs(animation_player.speed_scale) < 0.01 :
			animation_player.speed_scale = 0
		else :
			animation_player.speed_scale *= 0.99

func clamp_velocity() :
	if linear_velocity.length() > max_velocity :
		linear_velocity = 0.99 * max(max_velocity, current_wind_speed) * linear_velocity.normalized()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if control_enabled :
		var FPSCorrection: int = int(round(60 * delta))
		constant_force = propulsion_force(delta, FPSCorrection)
		constant_torque = air_puff_torque(delta, FPSCorrection) + free_fall_alignment_torque(delta)
		animation()
		propeller_audio()
		set_trail()
	else :
		trail.emitting = false
		constant_force = Vector3.ZERO
		constant_torque = Vector3.ZERO
	#print(global_position)
	
	clamp_velocity()

func _input(event: InputEvent) -> void:
	# Pause events
	if event.is_action_pressed("pause_play") :
		decay = true
		increase = false
		decrease = false
		air_puff = false
	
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
		air_puff = true
	
	if event.is_action_released("air_puff") :
		air_puff = false


func _on_area_3d_body_entered(body: Node3D) -> void:
	angular_decay = false
	decrease_animation_speed = true


func _on_area_3d_body_exited(body: Node3D) -> void:
	angular_decay = true
	decrease_animation_speed = false

# I could make it so that the normal free fall alignment matches the direction of gravity rather than always up
func _on_area_3d_area_entered(area: Area3D) -> void:
	if area.is_in_group("currents") :
		current_wind_speed = area.call("get_wind_speed")


func _on_area_3d_area_exited(area: Area3D) -> void:
	if area.is_in_group("currents") :
		current_wind_speed = 0
