extends RigidBody3D

var applyForce: bool = false

var forceDirection: Vector3 = Vector3(0, 1, 0)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	forceDirection = global_transform.basis.y


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if (applyForce) :
		add_constant_force(forceDirection * delta)
	print(constant_force)
	
func _input(event: InputEvent) -> void:
	if (event.is_action_pressed("propell_forward")) :
		applyForce = true
		print("Force is trying")
	if (event.is_action_released("propell_forward")) :
		applyForce = false
		print("Force stop")
