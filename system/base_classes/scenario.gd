class_name Scenario
extends Node

@export var camera_2d: CameraMovement
@onready var zoom_layer: CanvasLayer = %ZoomLayer

var active_zoom : Minigame

signal zoom_in

func _ready() -> void:
	SaveManager.var_changed.connect(_change_variable)

func _change_variable(variable, value) -> void:
	set(variable, value)

func open_zoom(scene: PackedScene) -> void:
	if scene == null:
		return
	if camera_2d:
			camera_2d.process_mode = Node.PROCESS_MODE_DISABLED
	zoom_in.emit()
	active_zoom = scene.instantiate()
	active_zoom.scenario = self
	active_zoom.closed.connect(_on_zoom_closed)
	await SceneManager.transition_layer.transition_in()
	zoom_layer.add_child(active_zoom)
	SceneManager.transition_layer.transition_out()

func _on_zoom_closed() -> void:
	await SceneManager.transition_layer.transition_in()
	if is_instance_valid(active_zoom):
		active_zoom.queue_free()
	camera_2d.process_mode = Node.PROCESS_MODE_INHERIT
	SceneManager.transition_layer.transition_out()
