class_name OptionsMenu
extends Control

signal config_close

var busy := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_interactive(false)

func open() -> void:
	busy = true
	visible = true
	await ChalkFx.write(get_children(), 0.25)
	_set_interactive(true)
	busy = false

func _on_close_button_button_up() -> void:
	if busy:
		return
	busy = true
	_set_interactive(false)
	await ChalkFx.erase(get_children(), 0.25)
	config_close.emit()

func _set_interactive(enabled: bool) -> void:
	for control in get_children():
		if enabled: control.mouse_filter = Control.MOUSE_FILTER_STOP 
		else: control.mouse_filter = Control.MOUSE_FILTER_IGNORE

## --- AUDIO OPTIONS ---
func _on_mute_music_button_toggled(toggled_on: bool) -> void:
	AudioServer.set_bus_mute(1, toggled_on)

func _on_mute_sound_button_toggled(toggled_on: bool) -> void:
	AudioServer.set_bus_mute(2, toggled_on)

func _on_master_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(0, value)

func _on_music_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(1, value)

func _on_sound_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(2, value)
