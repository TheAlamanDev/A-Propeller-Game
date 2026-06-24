extends Control

func _ready() -> void:
	#hide()
	pass

func resume() -> void :
	print(Time.get_ticks_msec())
	get_tree().paused = false
	hide()

func pause() -> void :
	get_tree().paused = true
	show()

func esc_pause_toggle() -> void :
	if get_tree().paused :
		resume()
	else :
		pause()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_play") :
		#print("esc")
		esc_pause_toggle()

func _on_resume_pressed() -> void:
	resume()


func _on_restart_pressed() -> void:
	resume()
	get_tree().reload_current_scene()


func _on_quit_pressed() -> void:
	get_tree().quit()
