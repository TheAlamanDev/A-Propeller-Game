extends Panel

@onready var star_label: Label = $StarsCollected/StarLabel
@onready var time_label: Label = $TimeTaken/TimeLabel

var formatted_time: Vector3i

func ms_time_to_formatted(time_ms: int) -> Vector3i:
	var ms: int = time_ms % 1000
	var sec: int = (time_ms / 1000) % 60
	var mins: int = ((time_ms / 1000) / 60)
	return Vector3i(mins, sec, ms)

func end_of_level_stats(stars: int, stars_total: int, time_taken: int) -> void :
	star_label.text = str(stars) + " / " + str(stars_total)
	formatted_time = ms_time_to_formatted(time_taken)
	time_label.text = str(formatted_time.x) + ":" + str(formatted_time.y) + "." + str(formatted_time.z)
