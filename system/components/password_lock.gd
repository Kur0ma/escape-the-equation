class_name PasswordLock
extends VBoxContainer

@onready var label: Label = $Panel/Label

const MIN_NUMBER : int = 0
const MAX_NUMBER : int = 9

var current_number : int = 0:
	set(value):
		if value > MAX_NUMBER:
			value = MIN_NUMBER
		elif value < MIN_NUMBER:
			value = MAX_NUMBER
		current_number = value


signal number_changed

func _ready() -> void:
	_update_label()

func _on_up_button_button_down() -> void:
	current_number -= 1
	_update_label()
	pass # Replace with function body.


func _on_down_button_button_down() -> void:
	current_number += 1
	_update_label()
	pass # Replace with function body.

func _update_label() -> void:
	label.text = str(current_number)
	number_changed.emit()
