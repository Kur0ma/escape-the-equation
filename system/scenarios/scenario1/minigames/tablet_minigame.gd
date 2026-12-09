extends Minigame

const NUMBERS_FONT = preload("uid://c6qchcwntuu1g")

enum NumSet { NATURAL, INTEGER, RATIONAL }

const STAGE_ZOOMS: Array[float] = [0.2, 4.0, 24.0]
const STAGE_TITLES: Array[String] = [
	"Naturals (ℕ)",
	"Integers (ℤ)",
	"Rationals (ℚ)"
]


const LONG_PRESS_SEC: float = 0.25
const TAP_SLOP: float = 8.0

var number_pool: Array[Dictionary] = [
	{"text": "29",     "set": NumSet.NATURAL},
	{"text": "83",     "set": NumSet.NATURAL},
	{"text": "7",    "set": NumSet.NATURAL},
	{"text": "142",    "set": NumSet.NATURAL},
	{"text": "-13",    "set": NumSet.INTEGER},
	{"text": "-32",   "set": NumSet.INTEGER},
	{"text": "-349",    "set": NumSet.INTEGER},
	{"text": "-54",   "set": NumSet.INTEGER},
	{"text": "-1/3",   "set": NumSet.RATIONAL},
	{"text": "3.14", "set": NumSet.RATIONAL},
	{"text": "104.5",   "set": NumSet.RATIONAL},
	{"text": "5/2",   "set": NumSet.RATIONAL},
]

@onready var tablet_rect: ColorRect = %TabletRect
@onready var black_panel: Control = %BlackPanel
@onready var numbers_container: VBoxContainer = %NumbersContainer
@onready var scroll: ScrollContainer = %Scroll
@onready var set_label: Label = %SetLabel
@onready var card_rect: Interactable = $CardRect
@onready var tablet_sprite: AnimatedSprite2D = $TabletSprite

@onready var audio_correct: AudioStreamPlayer = $AudioCorrect
@onready var audio_zoom: AudioStreamPlayer = $AudioZoom
@onready var audio_open_disk: AudioStreamPlayer = $AudioOpenDisk

var current_stage: int = 0
var shader_mat: ShaderMaterial

var all_buttons: Array[Button]

var held_button: Button = null
var carry_ready: bool = false
var press_id: int = 0
var carry_tween: Tween


var finger_down: bool = false
var finger_travel: float = 0.0
var scroll_accum: float = 0.0


func _ready() -> void:
	shader_mat = tablet_rect.material as ShaderMaterial
	
	tablet_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	tablet_rect.set_drag_forwarding(Callable(), _can_drop_on_green, _drop_on_green)
	
	black_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	black_panel.set_drag_forwarding(Callable(), _can_drop_on_black, _drop_on_black)
	
	if SaveManager.is_tablet_open:
		set_label.text = "Complete!"
		tablet_sprite.play("open")
		if SaveManager.has_yellow_keycard:
			card_rect.queue_free()
	else:
		_spawn_number_buttons()
		_set_stage(0, true)


func _process(_delta: float) -> void:
	var current_zoom: float = shader_mat.get_shader_parameter("zoom")
	var rect_aspect: float = shader_mat.get_shader_parameter("rect_aspect")
	
	for child in tablet_rect.get_children():
		if child is Label and child.has_meta("z_uv"):
			var z_uv: Vector2 = child.get_meta("z_uv")
			var spawn_zoom: float = child.get_meta("spawn_zoom")
			
			var uv := (z_uv / current_zoom) / Vector2(rect_aspect, 1.0)
			var target_center := (uv + Vector2(0.5, 0.5)) * tablet_rect.size
			
			var zoom_ratio := spawn_zoom / current_zoom
			child.scale = Vector2.ONE * zoom_ratio
			child.position = target_center - (child.size * child.scale) * 0.5




func _spawn_number_buttons() -> void:
	number_pool.shuffle()
	for item in number_pool:
		var btn := Button.new()
		btn.mouse_filter = Control.MOUSE_FILTER_PASS
		btn.custom_minimum_size = Vector2(128, 128)
		btn.text = item["text"]
		btn.add_theme_font_override("font", NUMBERS_FONT)
		btn.add_theme_font_size_override("font_size", 48)
		btn.set_meta("num_set", item["set"])
		
		btn.button_down.connect(_on_number_button_down.bind(btn))
		btn.button_up.connect(_reset_carry)
		btn.gui_input.connect(_on_number_gui_input.bind(btn))
		
		btn.set_drag_forwarding(
			_get_button_drag_data.bind(btn),
			_can_drop_on_black,
			_drop_on_black
		)
		all_buttons.append(btn)
		numbers_container.add_child(btn)


func _on_number_gui_input(event: InputEvent, btn: Button) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		btn.accept_event()
		finger_down = touch.pressed
		finger_travel = 0.0
		scroll_accum = 0.0
		if not touch.pressed:
			_reset_carry()
	
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		btn.accept_event()
		
		if not finger_down:
			return
		if carry_ready or get_viewport().gui_is_dragging():
			return
		
		finger_travel += drag.relative.length()
		if finger_travel > TAP_SLOP:
			press_id += 1

		scroll_accum -= drag.relative.y
		var whole: int = int(scroll_accum)
		scroll_accum -= whole
		scroll.scroll_vertical += whole


func _on_number_button_down(btn: Button) -> void:
	_reset_carry()
	held_button = btn
	var my_id := press_id
	
	await get_tree().create_timer(LONG_PRESS_SEC).timeout
	
	if my_id != press_id or not is_instance_valid(btn):
		return
	
	carry_ready = true
	_show_carrying(btn)


func _show_carrying(btn: Button) -> void:
	btn.pivot_offset = btn.size * 0.5
	if carry_tween and carry_tween.is_valid():
		carry_tween.kill()
	carry_tween = create_tween().set_parallel(true)
	carry_tween.tween_property(btn, "scale", Vector2(1.12, 1.12), 0.1)
	carry_tween.tween_property(btn, "modulate", Color(1.0, 1.0, 0.7), 0.1)
	
	Input.vibrate_handheld(30)



func _reset_carry() -> void:
	press_id += 1
	carry_ready = false
	
	if carry_tween and carry_tween.is_valid():
		carry_tween.kill()
	carry_tween = null
	
	if is_instance_valid(held_button):
		held_button.scale = Vector2.ONE
		held_button.modulate = Color.WHITE
	held_button = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		finger_down = false
		_reset_carry()


func _get_button_drag_data(_at_position: Vector2, btn: Button) -> Variant:
	if not btn.visible or btn.disabled:
		return null

	if not carry_ready:
		return null

	press_id += 1
	if carry_tween and carry_tween.is_valid():
		carry_tween.kill()
	held_button = btn
	btn.scale = Vector2.ONE
	btn.modulate = Color(1, 1, 1, 0.35)
	
	_create_drag_preview(btn.text)
	return {"from": "black", "button": btn}


func _get_label_drag_data(_at_position: Vector2, lbl: Label) -> Variant:
	if lbl.get_meta("locked", false):
		return null
	_create_drag_preview(lbl.text)
	return {"from": "green", "label": lbl}


func _create_drag_preview(text: String) -> void:
	var preview := Label.new()
	preview.text = text
	preview.add_theme_font_size_override("font_size", 32)
	set_drag_preview(preview)


func _can_drop_on_green(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and (data["from"] == "black" or data["from"] == "green")


func _can_drop_on_black(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data["from"] == "green"


func _drop_on_black(_at_position: Vector2, data: Variant) -> void:
	var lbl: Label = data["label"]
	var btn: Button = lbl.get_meta("source_button")
	
	lbl.visible = false
	lbl.queue_free()
	btn.visible = true
	
	_check_stage_completion()


func _drop_on_green(_at_position: Vector2, data: Variant) -> void:
	var drop_center: Vector2 = tablet_rect.get_local_mouse_position()
	
	if data["from"] == "black":
		var btn: Button = data["button"]
		btn.visible = false
		
		var lbl := Label.new()
		lbl.text = btn.text
		lbl.add_theme_font_size_override("font_size", 32)
		lbl.mouse_filter = Control.MOUSE_FILTER_STOP
		lbl.set_meta("num_set", btn.get_meta("num_set"))
		lbl.set_meta("source_button", btn)
		lbl.set_meta("locked", false)
		
		lbl.set_drag_forwarding(
			_get_label_drag_data.bind(lbl),
			_can_drop_on_green,
			_drop_on_green
		)
		tablet_rect.add_child(lbl)
		
		lbl.reset_size()
		lbl.position = drop_center - lbl.size * 0.5
		_save_label_ring_coords(lbl, drop_center)
		
		_check_stage_completion()
		
	elif data["from"] == "green":
		var lbl: Label = data["label"]
		lbl.position = drop_center - (lbl.size * lbl.scale) * 0.5
		_save_label_ring_coords(lbl, drop_center)


func _save_label_ring_coords(lbl: Label, center_pos: Vector2) -> void:
	var current_zoom: float = shader_mat.get_shader_parameter("zoom")
	var rect_aspect: float = shader_mat.get_shader_parameter("rect_aspect")
	
	var uv := ((center_pos / tablet_rect.size) - Vector2(0.5, 0.5)) * Vector2(rect_aspect, 1.0)
	lbl.set_meta("z_uv", uv * current_zoom)
	lbl.set_meta("spawn_zoom", current_zoom)



func _check_stage_completion() -> void:
	var expected_count: int = 0
	for item in number_pool:
		if item["set"] == current_stage:
			expected_count += 1
	
	var placed_correct: int = 0
	var active_labels: Array[Label] = []
	
	for child in tablet_rect.get_children():
		if child is Label and child.visible and not child.is_queued_for_deletion() and not child.get_meta("locked", false):
			active_labels.append(child)
			if child.get_meta("num_set") == current_stage:
				placed_correct += 1
			else:
				return
	
	if placed_correct == expected_count:
		for lbl in active_labels:
			lbl.set_meta("locked", true)
			lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lbl.modulate = Color(0.7, 1.0, 0.85, 0.85)
		_advance_stage()

func _set_stage(stage: int, instant: bool = false) -> void:
	current_stage = stage
	set_label.text = STAGE_TITLES[stage]
	shader_mat.set_shader_parameter("active_stage", stage)
	
	var target_zoom: float = STAGE_ZOOMS[stage]
	if instant:
		shader_mat.set_shader_parameter("zoom", target_zoom)
	else:
		await audio_correct.finished
		audio_zoom.play()
		var tween := create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(shader_mat, "shader_parameter/zoom", target_zoom, 1.5)
		await tween.finished
		for btn in all_buttons:
			btn.disabled = false

func _advance_stage() -> void:
	if current_stage < NumSet.RATIONAL:
		_set_stage(current_stage + 1)
		audio_correct.play()
		for btn in all_buttons:
			btn.disabled = true
	else:
		audio_correct.play()
		await audio_correct.finished
		audio_open_disk.play()
		SaveManager.is_tablet_open = true
		set_label.text = "Complete!"
		tablet_sprite.play("open")
		card_rect.visible = true




func _on_return_button_button_down() -> void:
	SceneManager.load_scene(SceneManager.TABLE)


func _on_card_rect_interacted(_item: Variant) -> void:
	SaveManager.has_yellow_keycard = true
	SceneManager.inventory.add_item_by_id(&"keycard_yellow")
	card_rect.queue_free()
