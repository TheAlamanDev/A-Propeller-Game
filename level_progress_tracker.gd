extends Node3D

var time_taken: float
var time_started: float

var collectibles_collected: int

var air_puffed: float

var time_outs: int = 0

@onready var level_start_timer: Timer = $LevelStartTimer

func _on_level_start_timer_timeout() -> void:
	if time_outs >= 2 :
		level_start_timer.one_shot = true
	
	if  time_outs == 3 :
		print(" Start! ")
		time_started = Time.get_ticks_msec()
	else :
		print(3 - time_outs)
	
	time_outs += 1
	
