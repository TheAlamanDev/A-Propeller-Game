extends Panel

#func _ready() -> void:
	#print(get_viewport_rect().end)
	#get_tree().get_root().size_changed.connect(update_window)
#
#func update_window():
	#size = get_viewport_rect().end
