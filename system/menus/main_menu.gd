extends Control

@onready var buttons: Control = %Buttons

var busy := false


func _ready() -> void:
	await get_tree().physics_frame
	SceneManager.options_menu.connect("config_close", config_close)


func _on_start_button_button_down() -> void:
	if busy:
		return
	busy = true
	SceneManager.change_scene(SceneManager.Scene.Scenario1, true)
	await SceneManager.scene_changed
	queue_free()

func _on_config_button_button_down() -> void:
	if busy:
		return
	busy = true
	await ChalkFx.erase(buttons.get_children(), 0.25)
	SceneManager.options_menu.open()


func config_close() -> void:
	await ChalkFx.write(buttons.get_children(), 0.25)
	busy = false


func _on_quit_button_button_down() -> void:
	if busy or SceneManager.transition_layer.tween.is_running():
		return
	await SceneManager.transition_layer.transition_in()
	get_tree().quit()
