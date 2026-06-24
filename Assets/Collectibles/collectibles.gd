extends Node3D

func _on_area_entered(area: Area3D) -> void:
	if area.is_in_group("collectibles") :
		area.call("collected")
	if area.is_in_group("finish_line") :
		get_tree().current_scene.call("level_end_process")
		get_parent().control_enabled = false
