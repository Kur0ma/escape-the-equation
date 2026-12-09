class_name Interactable
extends TextureButton

signal interacted(item)

func _ready() -> void:
	button_down.connect(_interact)

func _interact(interact_item : Item = null) -> void:
	interacted.emit(interact_item)
	pass
