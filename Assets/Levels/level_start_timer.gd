extends Timer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if get_tree().current_scene.is_in_group("levels") :
		start()
		print("Start")
		
