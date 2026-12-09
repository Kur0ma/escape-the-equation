class_name TransitionLayer
extends CanvasLayer

@onready var fade_rect: ColorRect = %FadeRect
@onready var blink_rect: ColorRect = %BlinkRect

@export var fade_time : float = 0.25
@export var blink_time : float = 0.5

var tween : Tween

signal transitioned_in
signal transitioned_out

func transition_in(timer : float = fade_time) -> void:
	tween = create_tween()
	tween.tween_property(fade_rect, "modulate", Color(0,0,0,1), timer)
	await tween.finished
	transitioned_in.emit()

func transition_out(timer : float = fade_time) -> void:
	tween = create_tween()
	tween.tween_property(fade_rect, "modulate", Color(0,0,0,0), timer)
	await tween.finished
	transitioned_out.emit()

func blink_in(timer: float = blink_time) -> void:
	var blink_tween := create_tween()
	blink_tween.tween_method(_set_open_amount, 1.0, 0.0, timer).set_trans(Tween.TRANS_SINE)  # open -> closed
	await blink_tween.finished

func blink_out(timer: float = blink_time) -> void:
	var blink_tween := create_tween()
	blink_tween.tween_method(_set_open_amount, 0.0, 1.0, timer).set_trans(Tween.TRANS_SINE)  # closed -> open
	await blink_tween.finished

func _set_open_amount(value: float) -> void:
	blink_rect.set_instance_shader_parameter("open_amount", value)
