class_name AnimatedPanel
extends Panel

var tween : Tween
var animation_time : float = 0.1

signal panel_opened
signal panel_closed

func _ready() -> void:
	pivot_offset_ratio = Vector2(0.5, 0.5)
	scale = Vector2.ZERO

func open_panel() -> void:
	tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ONE, animation_time)
	tween.play()
	await tween.finished
	panel_opened.emit()

func close_panel() -> void:
	if tween.is_valid() and tween.is_running():
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ZERO, animation_time)
	tween.play()
	await tween.finished
	panel_closed.emit()
