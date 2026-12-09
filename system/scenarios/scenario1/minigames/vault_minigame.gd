extends Minigame

@onready var sprite: AnimatedSprite2D = $sprite
@onready var line_2d: Line2D = $Line2D
@onready var points: Node2D = %Points
@onready var correct_order : Array[Marker2D] = [%Point, %Point2, %Point3, %Point4, %Point5, %Point6, %Point]
var current_order : Array[Marker2D]
@onready var screen: ColorRect = $sprite/screen
@onready var card_rect: Interactable = $CardRect
@onready var lens_rect: Interactable = $LensRect

@onready var audio_point_connect: AudioStreamPlayer = $AudioPointConnect
@onready var audio_error: AudioStreamPlayer = $AudioError
@onready var audio_open: AudioStreamPlayer = $AudioOpen

var all_buttons : Array[Button]

func _ready() -> void:
	for button : Button in points.find_children("*", "Button"):
		all_buttons.append(button)
		button.connect("button_down", _button_pressed.bind(button.get_parent()))
	if SaveManager.is_vault_open == true:
		points.queue_free()
		sprite.play("open")
		screen.visible = false
		lens_rect.visible = true
		card_rect.visible = true
		if SaveManager.has_projector_lens:
			lens_rect.queue_free()
		if SaveManager.has_green_keycard:
			card_rect.queue_free()

func _button_pressed(point) -> void:
	current_order.append(point)
	line_2d.add_point(point.position)

	for i in current_order.size():
		if current_order[i] != correct_order[i]:
			clean()
			return
	
	audio_point_connect.play()
	
	if current_order.size() == correct_order.size():
		SaveManager.is_vault_open = true
		audio_open.play()
		points.queue_free()
		await audio_open.finished
		
		#points.queue_free()
		line_2d.queue_free()
		sprite.play("open")
		screen.visible = false
		lens_rect.visible = true
		card_rect.visible = true


func clean() -> void:
	audio_error.play()
	current_order.clear()
	line_2d.clear_points()

func _on_lens_rect_interacted(_item : Item) -> void:
	SaveManager.has_projector_lens = true
	SceneManager.inventory.add_item_by_id(&"projector_lens")
	lens_rect.queue_free()
	pass # Replace with function body.


func _on_card_rect_interacted(_item : Item) -> void:
	SaveManager.has_green_keycard = true
	SceneManager.inventory.add_item_by_id(&"keycard_green")
	card_rect.queue_free()
	pass # Replace with function body.
