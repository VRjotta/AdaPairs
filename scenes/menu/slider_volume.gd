extends HSlider

@export var bus_name: String = "Master"
var bus_index: int

func _ready() -> void:
	bus_index = AudioServer.get_bus_index(bus_name)
	value = 0.5
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))

func _on_value_changed(new_value: float) -> void:
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(new_value))
	AudioServer.set_bus_mute(bus_index, new_value == 0)
