extends Control

@onready var return_button: Button = $ReturnButton

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	return_button.button_down.connect(get_parent()._close)
