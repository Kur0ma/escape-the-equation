extends Minigame

@onready var interactable: Interactable = %Interactable
@onready var projector_lens: TextureRect = %ProjectorLens
@onready var audio_projector_on: AudioStreamPlayer = $AudioProjectorOn
@onready var audio_projector_off: AudioStreamPlayer = $AudioProjectorOff
@onready var audio_projector_lens: AudioStreamPlayer = $AudioProjectorLens

const MIN_ANGLE := 0.0
const MAX_ANGLE := 3.0 * PI / 2.0   

const STATE_ANGLES = {
	0: 0.0,             # Top / Off
	1: PI / 2.0,        # Right
	2: PI,              # Bottom
	3: 3.0 * PI / 2.0,  # Left  (was -PI/2)
}

var current_state: int = 0:
	set(value):
		current_state = value
		scenario.projector_state = value
var is_dragging: bool = false
var _last_pointer_angle: float = 0.0

signal state_changed(new_state: int)

func _ready() -> void:
	current_state = scenario.projector_state
	projector_lens.rotation = STATE_ANGLES.get(current_state)
	projector_lens.mouse_filter = Control.MOUSE_FILTER_STOP
	if not SaveManager.has_used_projector_lens:
		projector_lens.visible = false

func _on_projector_lens_gui_input(event: InputEvent) -> void:
	if not SaveManager.has_used_projector_lens:
		return

	if event is InputEventScreenTouch:
		if event.pressed:
			is_dragging = true
			var center = projector_lens.size / 2.0
			_last_pointer_angle = (event.position - center).angle()
		elif is_dragging:
			is_dragging = false
			_snap_to_state()
		return

	if is_dragging and (event is InputEventScreenDrag):
		var center = projector_lens.size / 2.0
		var pointer_angle = (event.position - center).angle()


		var delta = wrapf(pointer_angle - _last_pointer_angle, -PI, PI)
		_last_pointer_angle = pointer_angle

		projector_lens.rotation = clampf(
			projector_lens.rotation + delta,
			MIN_ANGLE, MAX_ANGLE
		)

func _snap_to_state() -> void:
	audio_projector_lens.play()
	var current_rot = projector_lens.rotation
	var best_state := 0
	var best_target := 0.0
	var best_diff := INF

	for state in STATE_ANGLES:
		var base: float = STATE_ANGLES[state]
		# State 0 (and any endpoint state) can be reached from either end
		for k in [-1, 0, 1]:
			var candidate: float = base + k * TAU
			if candidate < MIN_ANGLE - 0.001 or candidate > MAX_ANGLE + 0.001:
				continue
			candidate = clampf(candidate, MIN_ANGLE, MAX_ANGLE)
			var diff: float = abs(current_rot - candidate)
			if diff < best_diff:
				best_diff = diff
				best_state = state
				best_target = candidate

	var last_state = current_state
	current_state = best_state
	if current_state == 0 and last_state != 0:
		audio_projector_off.play()
	elif current_state != 0 and last_state == 0:
		audio_projector_on.play()

	var tween = create_tween()
	tween.tween_property(projector_lens, "rotation", best_target, 0.15)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)

	state_changed.emit(current_state)


func _on_interactable_interacted(item: Item) -> void:
	if item == null:
		return
	if item.id == &"projector_lens":
		SaveManager.has_used_projector_lens = true
		scenario.inventory.remove_item_by_id(&"projector_lens")
		projector_lens.visible = true
		projector_lens.mouse_filter = Control.MOUSE_FILTER_STOP
	pass # Replace with function body.
