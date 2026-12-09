class_name Minigame
extends Control

signal closed

var scenario : Node

func _close() -> void:
	closed.emit()
