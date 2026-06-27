extends Control

var in_level: bool

var current_gui_level: int = 0
var current_level: String

var time_spent_in_menu_in_game: int = 0
var last_menu_start_time: int
var time_exited_menu: int

var end_of_level: bool = false

@onready var dark_rectangle: Panel = $DarkRectangle
@onready var main_buttons: VBoxContainer = $MainButtons
@onready var resume_button: Button = $MainButtons/Resume
@onready var restart_button: Button = $MainButtons/Restart
@onready var game_label: Label = $GameLabel
@onready var current_gui: Label = $CurrentGUI
@onready var settings_button: Button = $SettingsButton
@onready var settings: Control = $Settings
@onready var end_of_label_statistics: Panel = $EndOfLabelStatistics
@onready var level: Node3D = $"../.."

func _ready() -> void:
	current_level = level.name
	#current_gui.text = current_level
	update_gui()
	



func end_of_level_stats(stars: int, stars_total: int, time_taken: int) -> void :
	end_of_label_statistics.end_of_level_stats(stars, stars_total, time_taken)
	current_gui_level += 1
	end_of_level = true
	update_gui()

func resume() -> void :
	get_tree().paused = false

func add_menu_time() -> void :
	if last_menu_start_time != 0 :
		time_spent_in_menu_in_game += time_exited_menu - last_menu_start_time

func pause() -> void :
	if !end_of_level :
		get_tree().paused = true
	
func update_gui() -> void :
	match current_gui_level:
		0:
			time_exited_menu = Time.get_ticks_msec()
			add_menu_time()
			resume()
			dark_rectangle.hide()
			main_buttons.hide()
			game_label.hide()
			#current_gui.show()
			settings_button.hide()
			settings.hide()
			if end_of_level :
				resume_button.hide()
				end_of_label_statistics.show()
			#current_gui.text = current_level
		1:
			last_menu_start_time = Time.get_ticks_msec()
			pause()
			dark_rectangle.show()
			main_buttons.show()
			game_label.show()
			#current_gui.show()
			settings_button.show()
			settings.hide()
			if end_of_level :
				resume_button.hide()
				end_of_label_statistics.show()
			#current_gui.text = "Menu"
		2:
			pause()
			dark_rectangle.show()
			main_buttons.hide()
			game_label.show()
			#current_gui.show()
			settings_button.hide()
			settings.show()
			if end_of_level :
				resume_button.hide()
				end_of_label_statistics.hide()
			#current_gui.text = "Settings"
	Input.MOUSE_MODE_VISIBLE

func esc_pause_toggle() -> void :
	if current_gui_level == 0 :
		current_gui_level += 1
	else :
		if !(end_of_level && current_gui_level == 1) :
			current_gui_level -= 1
	update_gui()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_play") :
		#print("esc")
		esc_pause_toggle()

func _on_resume_pressed() -> void:
	current_gui_level -= 1
	update_gui()


func _on_restart_pressed() -> void:
	resume()
	Global.game_controller.change_3d_scene(level.path)


func _on_quit_pressed() -> void:
	if Global.game_controller.current_3d_scene.name == "MainMenu" :
		get_tree().quit()
	else :
		Global.game_controller.change_3d_scene("res://Assets/Levels/main_menu.tscn")


func _on_settings_button_pressed() -> void:
	current_gui_level += 1
	update_gui()


func _on_return_pressed() -> void:
	current_gui_level -= 1
	update_gui()
