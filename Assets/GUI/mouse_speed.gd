extends Label

@export var mouse_sensitivity: float = 1

var camera_holder: Node3D

@onready var value_display: Label = $ValueDisplay

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if is_instance_valid($"../../../../../CameraHolder/Camera3D") :
		camera_holder = $"../../../../../CameraHolder/Camera3D"
		camera_holder.call("set_mouse_sensitivity", mouse_sensitivity / 50.0)
	else :
		# I am the only person using this code so this would not really be a problem
		#get_tree().quit()
		pass

func _on_value_changed(value: float) -> void:
	mouse_sensitivity = value
	camera_holder.call("set_mouse_sensitivity", mouse_sensitivity / 50.0)
	value_display.text = str(value)
