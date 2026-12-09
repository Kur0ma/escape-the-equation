extends Minigame

var camera_2d : CameraMovement
@onready var table_zoom: CanvasLayer = %TableZoomLayer
@onready var animated_sprite: AnimatedSprite2D = %AnimatedSprite

@onready var keycard_rect: Interactable = %KeycardRect

var active_zoom : Minigame



func _ready() -> void:
	await get_tree().physics_frame
	if SaveManager.is_box_open:
		animated_sprite.play("box_open")
		if !SaveManager.has_blue_keycard:
			keycard_rect.visible = true

func open_zoom(scene: PackedScene) -> void:
	camera_2d = SceneManager.current_scene.camera_2d
	if scene == null:
		return
	if camera_2d:
		camera_2d.process_mode = Node.PROCESS_MODE_DISABLED
	active_zoom = scene.instantiate()
	active_zoom.scenario = self
	active_zoom.closed.connect(_on_zoom_closed)
	await SceneManager.transition_layer.transition_in()
	table_zoom.add_child(active_zoom)
	SceneManager.transition_layer.transition_out()

func _on_zoom_closed() -> void:
	await SceneManager.transition_layer.transition_in()
	active_zoom.queue_free()
	if SaveManager.is_box_open:
		animated_sprite.play("box_open")
		if !SaveManager.has_blue_keycard:
			keycard_rect.visible = true
	SceneManager.transition_layer.transition_out()


func _on_keycard_rect_interacted(_item : Item) -> void:
	SaveManager.has_blue_keycard = true
	SceneManager.inventory.add_item_by_id(&"keycard_blue")
	keycard_rect.queue_free()
	pass # Replace with function body.
