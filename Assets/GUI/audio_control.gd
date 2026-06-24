extends Label

@export var bus_name: String
@onready var value_display: Label = $ValueDisplay
@onready var main_slider: HSlider = $MainSlider

var bus_id: int

func _ready() -> void:
	bus_id = AudioServer.get_bus_index(bus_name)
	value_display.text = str(int(main_slider.value * 100))

func _on_value_changed(value: float) -> void:
	var db = linear_to_db(value)
	AudioServer.set_bus_volume_db(bus_id, db)
	value_display.text = str(int(value * 100))
