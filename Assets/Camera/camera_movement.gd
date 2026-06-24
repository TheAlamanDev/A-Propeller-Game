extends Camera3D

var focus: bool = false

@export var mouse_sensitivity: float = 0.01
@export var max_camera_distance: float = 30

var camera_distance: float = 10
var zoom_delta: float = 0.5

@onready var cam_collider: RayCast3D = $"../CameraCollider"
@onready var parent_node: Node3D = $".."

func set_mouse_sensitivity(sensitivity: float) -> void :
	mouse_sensitivity = sensitivity

func move_camera(mouse_movement: Vector2) -> void :
	parent_node.rotate_y(- mouse_movement.x * mouse_sensitivity)
	#parent_node.transform.basis.x.y = 0
	if abs(parent_node.rotation.x - mouse_movement.y * mouse_sensitivity) < deg_to_rad(85) :
		parent_node.rotate_object_local(Vector3(1, 0, 0), - mouse_movement.y * mouse_sensitivity)
	parent_node.rotation.x = clampf(parent_node.rotation.x, deg_to_rad(-85), deg_to_rad(85))

func _ready() -> void:
	cam_collider.target_position.z = camera_distance

func _process(delta) -> void:
	if cam_collider.is_colliding() :
		global_transform.origin = cam_collider.get_collision_point()
	else :
		position = cam_collider.target_position

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("look_around") :
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		focus = true
	
	if event.is_action_released("look_around") :
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		focus = false
	
	if focus && event is InputEventMouseMotion :
		move_camera(event.screen_relative)
	
	if event.is_action_pressed("zoom_in") :
		camera_distance -= zoom_delta
		camera_distance = clampf(camera_distance, 4, max_camera_distance)
		cam_collider.target_position.z = camera_distance
	
	if event.is_action_pressed("zoom_out") :
		camera_distance += zoom_delta
		camera_distance = clampf(camera_distance, 4, max_camera_distance)
		cam_collider.target_position.z = camera_distance
	
	if event.is_action_pressed("pause_play") :
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		focus = false
