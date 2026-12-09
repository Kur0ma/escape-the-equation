extends Scenario

enum Zoom {
	PitagorasKeypad,
	PitagorasProjector
}

const ZOOM_SCENE : Dictionary[Zoom, String] = {
	Zoom.PitagorasKeypad : "res://scenes/levels/scenario1/minigames/pitagoras_keypad.tscn",
	Zoom.PitagorasProjector : "res://scenes/levels/scenario1/minigames/pitagoras_projector.tscn",
}

const PREPOSITIONS_DICT : Dictionary = {
	1 : "1, 2, 3 ∈ ℕ
-5, -2 ∈ ℕ
0.5, 1.2 ∈ ℤ
-2, -1 ∈ ℤ
π, √2 ∈ ℕ
4, 5 > 8
10 ≠ 10
-3, -4 < -5
1/3, 1/2 ∈ ℚ",
	2 : "4, 5, 7 > 2
1/4, 3/4 ∈ ℚ
-7, 8 ∈ ℤ
10, 15 ∈ ℕ
2.5, 3.5 ∈ ℤ
-3, -1 < 0
5/2, 7/2 > 1
5, 7 ≠ 3
8, 9, 10 ∈ ℤ",
	3 : "1/2, 3/4 ∈ ℤ
5/6 < 1/6
-5, -4 > -2
10, 20 ∈ ℕ
3.14, 2.71 ∈ ℤ
7, 8 < 4
5, 6 = 6
3/5, 4/5 ∈ ℚ
√2, √3 ∈ ℕ"
}

@onready var inventory: Inventory = %Inventory


@onready var projector_light: PointLight2D = %ProjectorLight
@onready var projector_beam: Polygon2D = %ProjectorBeam
@onready var projector_label: Label = %ProjectorLabel
@onready var pitagoras_head: AnimatedSprite2D = %PitagorasHead
@onready var wall_light: PointLight2D = %WallLight
@onready var wall_light_2: PointLight2D = %WallLight2
@onready var capsule: AnimatedSprite2D = %Capsule
@onready var vault_sprite: AnimatedSprite2D = %VaultSprite
@onready var hidden_message: Interactable = %HiddenMessage

@onready var blue_manager: ColorRect = %BlueManager
@onready var green_manager: ColorRect = %GreenManager
@onready var yellow_manager: ColorRect = %YellowManager
@onready var robot_label: RichTextLabel = %RobotLabel
@onready var robot: Sprite2D = %Robot
@onready var audio_robot: AudioStreamPlayer = %AudioRobot
@onready var door: AnimatedSprite2D = %Door
@onready var door_marker: Marker2D = %DoorMarker


@export var projector_state : int = 0:
	set(value):
		projector_state = value
		if projector_state != 0:
			projector_light.energy = 7
			projector_beam.visible = true
			projector_label.visible = true
			change_projector_label()
		else:
			projector_light.energy = 0
			projector_beam.visible = false
			projector_label.visible = false


@export var is_pitagoras_free : bool = false:
	set(value):
		is_pitagoras_free = value
		capsule.play("open")
		pitagoras_head.is_free = value
@export var has_used_projector_lens : bool = false:
	set(value):
		has_used_projector_lens = value
		capsule.play("closed_projector")
@export var is_vault_open : bool = false:
	set(value):
		is_vault_open = value
		if is_vault_open:
			print(10)
			vault_sprite.play("open")
@export var is_door_open : bool = false:
	set(value):
		is_door_open = value
		if is_door_open:
			door.play("open")

var is_robot_talking : bool = false

signal finished_animation

func _ready() -> void:
	super()
	await get_tree().create_timer(2.0).timeout
	var a_dur : float = 1.5
	var camera_tween := create_tween()
	camera_tween.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	camera_tween.tween_property(camera_2d, "zoom", Vector2(1,1), a_dur)
	camera_tween.parallel()
	camera_tween.tween_property(camera_2d, "global_position", Vector2(0,0), a_dur)
	await camera_tween.finished
	finished_animation.emit()
	SceneManager.register_inv(inventory)

func change_projector_label() -> void:
	match projector_state:
		1:
			projector_label.text = PREPOSITIONS_DICT[1]
		2:
			projector_label.text = PREPOSITIONS_DICT[2]
		3:
			projector_label.text = PREPOSITIONS_DICT[3]


func _on_pitagoras_head_glowing(value: bool) -> void:
	wall_light.enabled = value
	wall_light_2.enabled = value


func _on_hidden_message_interacted(_item: Variant) -> void:
	var tween : Tween = create_tween()
	tween.tween_property(hidden_message, "modulate", Color.TRANSPARENT, 0.5)
	await tween.finished
	hidden_message.queue_free()
	pass # Replace with function body.


func _on_robot_interact_interacted(_item: Variant) -> void:
	if is_robot_talking:
		return
	is_robot_talking = true
	var talk_time := 2.0
	var rest_scale := robot.scale
	var rest_pos := robot.position
	var rest_rot := robot.rotation


	var talk_tween: Tween = create_tween()
	var rand_speed = randf_range(0.25, 3)
	talk_tween.set_speed_scale(rand_speed)
	var beats := 1000
	audio_robot.finished.connect(audio_robot.play)
	audio_robot.play()
	audio_robot.pitch_scale = 1.1 * rand_speed
	for i in beats:
		var hop := randf_range(18.0, 32.0)
		var drift := randf_range(-6.0, 6.0)
		var tilt := randf_range(-0.18, 0.18)
		var big := randf_range(1.25, 1.5)  # how tall the stretch gets

		talk_tween.tween_property(robot, "scale", Vector2(rest_scale.x * 1.25, rest_scale.y * 0.7), 0.05)\
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		talk_tween.parallel().tween_property(robot, "position", rest_pos + Vector2(0, 5), 0.05)

		talk_tween.tween_property(robot, "scale", Vector2(rest_scale.x * (1.0 / big), rest_scale.y * big), 0.09)\
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		talk_tween.parallel().tween_property(robot, "position", rest_pos + Vector2(drift, -hop), 0.09)\
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		talk_tween.parallel().tween_property(robot, "rotation", rest_rot + tilt, 0.09)

		talk_tween.tween_property(robot, "scale", Vector2(rest_scale.x * 1.15, rest_scale.y * 0.85), 0.08)\
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		talk_tween.parallel().tween_property(robot, "position", rest_pos, 0.08)\
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		talk_tween.parallel().tween_property(robot, "rotation", rest_rot, 0.08)

		# Small pause between syllables
		talk_tween.tween_interval(randf_range(0.02, 0.08))

	# Text reveal, runs at the same time
	var tween: Tween = create_tween()
	tween.tween_property(robot_label, "visible_ratio", 1.0, talk_time)
	await tween.finished

	# Stop and settle back to rest with a bounce
	audio_robot.finished.disconnect(audio_robot.play)
	audio_robot.stop()
	talk_tween.kill()
	var settle := create_tween().set_parallel(true)
	settle.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	settle.tween_property(robot, "scale", rest_scale, 0.2)
	settle.tween_property(robot, "position", rest_pos, 0.2)
	settle.tween_property(robot, "rotation", rest_rot, 0.2)

	await get_tree().create_timer(4.0).timeout
	is_robot_talking = false
	robot_label.visible_ratio = 0.0


func _on_door_interact_interacted(_item: Variant) -> void:
	if is_door_open:
		camera_2d.set_process_unhandled_input(false)
		camera_2d.position_smoothing_enabled = false
		
		var tween = create_tween().set_parallel(true)

		tween.tween_property(camera_2d, "global_position", door_marker.global_position, 2.5)\
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(camera_2d, "zoom", Vector2(24, 24), 3.0)\
			.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
		
		await tween.finished
		SceneManager.change_scene(SceneManager.Scene.DemoEnding)
