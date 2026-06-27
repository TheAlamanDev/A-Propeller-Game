extends Node3D

@export var level_path: String

func _on_body_entered(body: Node3D) -> void:
	Global.game_controller.change_3d_scene(level_path)
