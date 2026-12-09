class_name InventoryAccess
extends Control

@export var current_item: Item = null:
	set(value):
		current_item = value
		_update_display()

@onready var texture_rect: TextureRect = $TextureRect

func _ready() -> void:
	if SceneManager and SceneManager.main and SceneManager.main.inventory:
		var inv = SceneManager.inventory
		if not inv.item_placed_on_target.is_connected(_on_item_placed_on_target):
			inv.item_placed_on_target.connect(_on_item_placed_on_target)

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		var inv = SceneManager.inventory
		
		if current_item != null:
			inv.inventory.append(current_item)
			inv._update_inventory()
			current_item = null
		else:
			inv.inventory_access = self
			inv.open()

func _on_item_placed_on_target(item: Item, target: Node) -> void:
	if target == self or is_ancestor_of(target):
		current_item = item

func _update_display() -> void:
	if not is_instance_valid(texture_rect):
		return
		
	if current_item != null:
		texture_rect.texture = current_item.icon
		texture_rect.visible = true
	else:
		texture_rect.texture = null
		texture_rect.visible = false
