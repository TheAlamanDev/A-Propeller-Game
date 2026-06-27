class_name GameController extends Node

@export var world_3d : Node3D

var current_3d_scene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.game_controller = self
	current_3d_scene = $World3D/MainMenu

func change_3d_scene(new_scene: String, delete: bool = true, keep_running: bool = false) -> void :
	if current_3d_scene != null :
		if delete :
			current_3d_scene.queue_free()
		elif keep_running :
			current_3d_scene.visible = false
		else :
			world_3d.remove_child(current_3d_scene)
	
	var new = load(new_scene).instantiate()
	world_3d.add_child(new)
	current_3d_scene = new
