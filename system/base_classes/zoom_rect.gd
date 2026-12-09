class_name ZoomRect
extends TextureButton

const ZOOM_RANDOMIZED = preload("uid://r7u0ovpcoegs")
@export var zoom_duration : float = 0.7
@export var target_zoom : Vector2 = Vector2(2, 2)


@export var scene : PackedScene

var _press_position : Vector2
var drag_threshold : float = 10.0 # Adjust this value based on screen sensitivity

var scenario : Node
var camera_2d : CameraMovement

func _ready() -> void:
	scenario = _find_zoom_handler()
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)

func _on_button_down() -> void:
	_press_position = get_global_mouse_position()

func _on_button_up() -> void:
	if get_global_mouse_position().distance_to(_press_position) < drag_threshold:
		_zoom_camera()

func _zoom_camera() -> void:
	camera_2d = SceneManager.current_scene.camera_2d
	var camera_pos : Vector2 = camera_2d.global_position
	
	if !is_instance_valid(camera_2d):
		return
	
	if camera_2d.is_zooming:
		return
	
	camera_2d.is_zooming = true
	
	var rect_center = global_position + (size / 2.0)
	
	# Use a Tween to smoothly animate the camera position and zoom at the same time
	AudioManager.play_sfx(ZOOM_RANDOMIZED)
	var tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
	tween.tween_property(camera_2d, "global_position", rect_center, zoom_duration)
	tween.tween_property(camera_2d, "zoom", target_zoom, zoom_duration)
	scenario.open_zoom(scene)
	
	## THIS IS REQUIRED TO BRING THE CAMERA BACK TO ITS INITIAL POSITION
	await SceneManager.transition_layer.transitioned_in
	tween.kill()
	camera_2d.global_position = camera_pos
	camera_2d.zoom = Vector2(1,1)
	await get_tree().create_timer(0.5).timeout
	camera_2d.is_zooming = false


### HELPER
func _find_zoom_handler() -> Node:
	var current := get_parent()
	while current != null:
		if current.has_method("open_zoom"):
			return current
		current = current.get_parent()
	push_warning("ZoomRect '%s' could not find a parent with open_zoom()." % name)
	return null
