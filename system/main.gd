class_name Main
extends Node

@onready var transition_layer: TransitionLayer = %TransitionLayer
@onready var scene_container: Node = %SceneContainer

@onready var options_menu: OptionsMenu = %OptionsMenu

func _ready() -> void:
	SceneManager.register(scene_container, transition_layer, options_menu)
	transition_layer.transition_out()
