class_name CameraMovement
extends Camera2D

@onready var audio: AudioStreamPlayer = $Audio

@export var is_main : bool = true
@export var walls: Array[Node2D]
@export var wall_shader: Shader
@export var depth_shift := 60.0

var current_index := 0
var swipe_start := Vector2.ZERO
var minimum_drag_distance := 100.0
var is_swiping := false
signal swiped

var size: Vector2
var overlay := CanvasLayer.new()
var cameras: Array[SubViewport] = []
var screens: Array[TextureRect] = []

var is_zooming : bool = false


func _ready() -> void:
	set_process_unhandled_input(false)
	size = get_viewport_rect().size
	for i in walls.size():
		walls[i].position.x = i * size.x
		walls[i].material = null

	overlay.visible = false
	add_child(overlay)
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.size = size
	overlay.add_child(black)

	for i in 2:
		var cam := SubViewport.new()
		cam.size = Vector2i(size)
		cam.world_2d = get_viewport().world_2d
		add_child(cam)
		cameras.append(cam)

		var screen := TextureRect.new()
		screen.texture = cam.get_texture()
		screen.material = ShaderMaterial.new()
		screen.material.shader = wall_shader
		overlay.add_child(screen)
		screens.append(screen)

func _unhandled_input(event: InputEvent) -> void:
	if !is_main or not event is InputEventScreenTouch:
		return
	if event.pressed:
		swipe_start = event.position
		return
	var swipe: Vector2 = event.position - swipe_start
	if !is_swiping and swipe.length() >= minimum_drag_distance and abs(swipe.x) > abs(swipe.y):
		_move_camera(-1 if swipe.x > 0 else 1)

func _move_camera(direction: int) -> void:
	is_swiping = true
	swiped.emit()
	audio.play()

	var next_index := posmod(current_index + direction, walls.size())
	var indices := [current_index, next_index]
	var near := []
	for i in 2:
		cameras[i].canvas_transform = Transform2D(0.0, size / 2.0 - Vector2(indices[i] * size.x, 0))
		cameras[i].render_target_update_mode = SubViewport.UPDATE_ALWAYS
		for node in get_tree().get_nodes_in_group("near"):
			if walls[indices[i]].is_ancestor_of(node):
				near.append([node, node.position.x, i])

	var turn := func(t: float) -> void:
		screens[0].material.set_shader_parameter("angle", -direction * t * PI / 2.0)
		screens[1].material.set_shader_parameter("angle", direction * (1.0 - t) * PI / 2.0)
		for item in near:
			var amount: float = -t if item[2] == 0 else 1.0 - t
			item[0].position.x = item[1] + direction * amount * depth_shift

	turn.call(0.0)
	await RenderingServer.frame_post_draw
	overlay.visible = true
	position.x = next_index * size.x
	reset_smoothing()

	var tween := create_tween()
	tween.tween_method(turn, 0.0, 1.0, 0.7)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished

	overlay.visible = false
	for item in near:
		item[0].position.x = item[1]
	for cam in cameras:
		cam.render_target_update_mode = SubViewport.UPDATE_DISABLED
	current_index = next_index
	is_swiping = false

func _on_scenario_1_finished_animation() -> void:
	set_process_unhandled_input(true)
