extends AnimatedSprite2D

@onready var audio_pitagoras: AudioStreamPlayer = $AudioPitagoras
@onready var eyes_light_1: PointLight2D = $EyesLight1
@onready var eyes_light_2: PointLight2D = $EyesLight2

signal glowing(value : bool)

var tween : Tween
var is_glowing : bool = false:
	set(value):
		is_glowing = value
		if value:
			tween_eyes_light(0.75)
		else:
			tween_eyes_light(0.0)

var is_free : bool = false:
	set(value):
		is_free = value
		if is_free:
			modulate = Color(1,1,1,1)
			position = Vector2(-479, 396)
			rotation_degrees = -70

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and is_free:
			change_state()

func change_state() -> void:
	if animation == "closed_eyes":
		play("open_eyes")
		audio_pitagoras.play()
		is_glowing = true
	else:
		play("closed_eyes")
		is_glowing = false
	
	glowing.emit(is_glowing)

func tween_eyes_light(value : float) -> void:
	tween = create_tween()
	tween.tween_property(eyes_light_1, "energy", value, 0.1)
	tween.parallel().tween_property(eyes_light_2, "energy", value, 0.1)
