extends Control

@onready var label: Label = $Label

var tween : Tween
var timer : float = 0.75

var is_next_tutorial : bool = false
var is_blinking : bool = false

var _blink_time : float = 0.0
@export var blink_speed : float = 3.0
@export var blink_min_alpha : float = 0.3

func _process(delta: float) -> void:
	if not is_blinking:
		return
	_blink_time += delta * blink_speed
	label.modulate.a = blink_min_alpha + (1.0 - blink_min_alpha) * (0.5 + 0.5 * cos(_blink_time))

func next_tutorial() -> void:
	var t := _start_fade_out()
	await t.finished
	is_next_tutorial = true
	label.text = "CLICK ON AN OBJECT TO ZOOM"
	var t2 := _start_fade_in()
	await t2.finished
	is_blinking = true

func finish_tutorial() -> void:
	if not is_next_tutorial:
		return
	var t := _start_fade_out()
	await t.finished
	queue_free()

func _start_fade_out() -> Tween:
	is_blinking = false
	_blink_time = 0.0
	label.modulate = Color.WHITE
	var t := create_tween()
	t.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	t.tween_property(label, "modulate", Color.TRANSPARENT, timer)
	return t

func _start_fade_in() -> Tween:
	label.modulate.a = 0.0
	var t := create_tween()
	t.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	t.tween_property(label, "modulate", Color.WHITE, timer)
	return t


func _on_scenario_1_finished_animation() -> void:
	tween = create_tween()
	tween.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(label, "modulate", Color.WHITE, timer)
	await tween.finished
	is_blinking = true
	pass # Replace with function body.
