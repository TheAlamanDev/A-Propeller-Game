extends Camera3D

var focus: bool = false

@export var mouse_speed: float = 0.01

@onready var cam_collider: RayCast3D = $"../CameraCollider"

func move_camera(mouse_movement: Vector2) -> void :
	get_parent_node_3d().rotate_y(- mouse_movement.x * mouse_speed)
	get_parent_node_3d().rotate_object_local(Vector3(1, 0, 0), - mouse_movement.y * mouse_speed)
	get_parent_node_3d().rotation.x = clampf(get_parent_node_3d().rotation.x, deg_to_rad(-85), deg_to_rad(85))
	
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
