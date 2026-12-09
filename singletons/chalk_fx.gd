extends CanvasLayer

const ERASE := preload("res://shaders/chalk_erase.gdshader")
const WRITE := preload("res://shaders/chalk_write.gdshader")

const GHOST := 0.07  # smudge visibility

@onready var eraser: Sprite2D = $Eraser
@onready var chalk: Sprite2D = $Chalk
@onready var audio_chalk: AudioStreamPlayer = $AudioChalk
@onready var audio_eraser: AudioStreamPlayer = $AudioEraser


func _ready() -> void:
	layer = 90
	eraser.hide()
	chalk.hide()


# Makes the words invisible
func prepare(items: Array) -> void:
	for item: Control in items:
		_setup(item, WRITE, 1, 0.03, 0.06)


func write(items: Array, time_each := 0.5) -> void:
	prepare(items)
	audio_chalk.play()
	for item: Control in items:
		await _animate(item, WRITE, 1, 0.03, 0.06, chalk, time_each)
		if item is BaseButton:
			item.mouse_filter = Control.MOUSE_FILTER_STOP
	audio_chalk.stop()


func erase(items: Array, time_each := 0.35) -> void:
	audio_eraser.play()
	for item: Control in items:
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for item: Control in items:
		await _animate(item, ERASE, 2, 0.12, 0.3, eraser, time_each)
	audio_eraser.stop()


func _setup(item: Control, shader: Shader, rows: int,
		softness: float, roughness: float) -> ShaderMaterial:
	if not item.material is ShaderMaterial:
		item.material = ShaderMaterial.new()
	var mat: ShaderMaterial = item.material
	mat.shader = shader
	if shader == ERASE:
		item.set_meta("erased", true)
	mat.set_shader_parameter("ghost_strength", GHOST if item.has_meta("erased") else 0.0)
	mat.set_shader_parameter("progress", 0.0)
	mat.set_shader_parameter("rows", rows)
	mat.set_shader_parameter("softness", softness)
	mat.set_shader_parameter("roughness", roughness)
	return mat


func _animate(item: Control, shader: Shader, rows: int, softness: float,
		roughness: float, tool_sprite: Sprite2D, duration: float) -> void:
	var mat := _setup(item, shader, rows, softness, roughness)
	var margin := (softness + roughness * 0.5) / rows
	var step := func(progress: float) -> void:
		mat.set_shader_parameter("progress", progress)
		var s := clampf(lerpf(-margin, 1.0 + margin, progress), 0.0, 0.9999) * rows
		var row := floorf(s)
		var t := s - row
		var uv := Vector2(t, (row + 0.5) / rows)
		if shader == ERASE:
			if int(row) % 2 == 1:
				uv.x = 1.0 - t
			if row < rows - 1:
				uv.y += smoothstep(0.85, 1.0, t) / rows
		else:
			uv.y += sin(t * 40.0) * 0.25
		tool_sprite.global_position = item.get_global_transform_with_canvas() * (uv * item.size)

	step.call(0.0)
	tool_sprite.show()
	var tween := create_tween()
	tween.tween_method(step, 0.0, 1.0, duration)
	await tween.finished
	tool_sprite.hide()
