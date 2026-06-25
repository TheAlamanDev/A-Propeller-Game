extends Node3D

var time_taken: float
var time_started: float

var collectibles_collected: int
var total_collectibles: int

var air_puffed: float

var time_outs: int = 0

@onready var propeller: RigidBody3D = $Propeller
@onready var gui: Control = $Propeller/GUI
@onready var collectibles: Node3D = $Collectibles
@onready var level_start_timer: Timer = $LevelStartTimer
@onready var count_down: Label = $Propeller/GUI/CountDown

signal level_started
signal level_ended

func _ready() -> void:
	add_to_group("levels")
	total_collectibles = collectibles.number_of_collectibles
	level_started.connect(propeller.control_enable)
	level_ended.connect(propeller.control_disable)

func level_end_process() -> void:
	time_taken = Time.get_ticks_msec() - time_started - gui.time_spent_in_menu_in_game
	print("Level Finished")
	print("Took: " + str(time_taken) + " ms")
	print("Collectibles: " + str(collectibles_collected) + "/" + str(total_collectibles))
	gui.end_of_level_stats(collectibles_collected, total_collectibles, time_taken)
	level_ended.emit()

func _on_level_start_timer_timeout() -> void:
	if time_outs > 3 :
		level_start_timer.one_shot = true
	
	if  time_outs == 3 :
		count_down.text = "Start!"
		time_started = Time.get_ticks_msec()
		level_started.emit()
	elif time_outs != 4 :
		print("DOWN")
		count_down.text = str(3 - time_outs)
	else :
		count_down.hide()
	
	time_outs += 1
	
