class_name AnimatedButton
extends Button

var tween : Tween = create_tween()
var button_max_scale : Vector2 = Vector2(1.1, 1.1)
var animation_time : float = 0.1

func _ready() -> void:
	pivot_offset_ratio = Vector2(0.5, 0.5)
	connect("mouse_entered", _mouse_entered)
	connect("mouse_exited", _mouse_exited)

func _mouse_entered() -> void:
	if tween.is_valid() and tween.is_running():
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "scale", button_max_scale, animation_time)
	tween.play()

func _mouse_exited() -> void:
	if tween.is_valid() and tween.is_running():
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1, 1), animation_time)
	tween.play()
