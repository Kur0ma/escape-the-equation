class_name Inventory
extends Control

signal item_placed_on_target(item: Item, target: Node)

@export var slide_duration: float = 0.25

@export var item_database: Array[Item] = []

@onready var animated_panel: AnimatedPanel = %AnimatedPanel
@onready var toggle_button: Button = %ToggleButton
@onready var animated_sprite_2d: AnimatedSprite2D = $HBoxContainer/ToggleButton/AnimatedSprite2D

@onready var grid_container: Control = %GridContainer if has_node("%GridContainer") else %VBoxContainer

@export var inventory_access: InventoryAccess
@export var inventory: Array[Item] = []:
	set(value):
		inventory = value
		if is_inside_tree():
			_update_inventory()

var waiting_for_click: bool = false
var selected_item: Item = null
var drag_preview: TextureRect = null
var is_open: bool = true
var slide_tween: Tween

func _ready() -> void:
	close()
	if is_instance_valid(animated_panel):
		animated_panel.scale = Vector2.ONE
	
	_update_inventory()
	
	if is_instance_valid(toggle_button):
		toggle_button.pressed.connect(toggle_panel)

# Look up an Item resource by its id (StringName)
func get_item_by_id(item_id: StringName) -> Item:
	for item in item_database:
		if item and item.id == item_id:
			return item
	push_warning("Item with id '%s' not found in item_database." % item_id)
	return null

# Add item to inventory using StringName
func add_item_by_id(item_id: StringName) -> bool:
	var item := get_item_by_id(item_id)
	if item != null:
		inventory.append(item)
		_update_inventory()
		return true
	return false

# Remove item from inventory using StringName
func remove_item_by_id(item_id: StringName) -> bool:
	for i in range(inventory.size()):
		if inventory[i] and inventory[i].id == item_id:
			inventory.remove_at(i)
			_update_inventory()
			return true
	return false

func toggle_panel() -> void:
	if is_open:
		close()
	else:
		open()

func open() -> void:
	animated_sprite_2d.play("open")
	is_open = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_animate_slide(0.0)

func close() -> void:
	animated_sprite_2d.play("default")
	is_open = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clear_selection()
	
	var panel_width: float = animated_panel.size.x if is_instance_valid(animated_panel) else 200.0
	_animate_slide(panel_width)

func _animate_slide(target_x_offset: float) -> void:
	if slide_tween and slide_tween.is_running():
		slide_tween.kill()

	slide_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	slide_tween.tween_property(self, "position:x", target_x_offset, slide_duration)

func _update_inventory() -> void:
	if not grid_container:
		return

	for child in grid_container.get_children():
		child.queue_free()

	for item in inventory:
		if item == null:
			continue
		
		var button := Button.new()
		button.icon = item.icon
		button.expand_icon = true
		button.custom_minimum_size = Vector2(48, 48)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		
		grid_container.add_child(button)
		button.set_drag_forwarding(_get_item_drag_data.bind(item), Callable(), Callable())


func _get_item_drag_data(_at_position: Vector2, item: Item) -> Variant:
	selected_item = item

	var icon := TextureRect.new()
	icon.texture = item.icon
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size = Vector2(96, 96)
	icon.position = -icon.size * 0.5  # center it on the finger

	var preview := Control.new()
	preview.add_child(icon)
	set_drag_preview(preview)

	return {"from": "inventory", "item": item}

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END and selected_item != null:
		_drop_item(get_viewport().get_mouse_position())

func _drop_item(drop_position: Vector2) -> void:
	var item := selected_item
	_clear_selection()

	if _is_over(animated_panel, drop_position):
		return

	var target := get_target_at_position(drop_position)
	if target != null:
		target._interact(item)
		item_placed_on_target.emit(item, target)

	close()

func get_target_at_position(screen_pos: Vector2) -> Interactable:
	for node in get_tree().get_nodes_in_group(&"interactable"):
		var target := node as Interactable
		if target and target.is_visible_in_tree() and _is_over(target, screen_pos):
			return target
	return null

func _is_over(control: Control, screen_pos: Vector2) -> bool:
	var local_pos := control.get_global_transform_with_canvas().affine_inverse() * screen_pos
	return Rect2(Vector2.ZERO, control.size).has_point(local_pos)

func _clear_selection() -> void:
	selected_item = null

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		close()
