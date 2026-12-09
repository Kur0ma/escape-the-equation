extends Minigame

const CONFIRM_COLOR := Color(0.308, 0.84, 0.0, 1.0)
const ERROR_COLOR := Color(0.71, 0.0, 0.0, 1.0)

@export var answer : String
@onready var button_container: GridContainer = $ButtonContainer
@onready var current_answer_label: Label = $CurrentAnswerLabel

@onready var audio_button: AudioStreamPlayer = %AudioButton
@onready var audio_right: AudioStreamPlayer = %AudioRight
@onready var audio_wrong: AudioStreamPlayer = %AudioWrong
@onready var audio_pitagoras_head: AudioStreamPlayer = %AudioPitagorasHead

var current_answer : String:
	set(value):
		current_answer = value
		current_answer_label.text = value

var tween : Tween


var shake_amount : float
var shake_decay : float = 40.0


func _ready() -> void:
	for button : Button in button_container.find_children("*", "Button"):
		button.connect("button_down", _button_down.bind(button.text))

func _physics_process(delta: float) -> void:
	if shake_amount > 0:
		shake_amount = max(0, shake_amount - shake_decay * delta)
		self.position = Vector2(randf_range(-shake_amount, shake_amount), randf_range(-shake_amount, shake_amount))
	elif shake_amount <= 0:
		self.position = Vector2(0,0)

func _button_down(text : String) -> void:
	if text == "" or SaveManager.is_pitagoras_free:
		return
	if current_answer.length() < answer.length():
		audio_button.play()
		current_answer += text
	pass 

func error() -> void:
	audio_wrong.play()
	await _animate_error()
	current_answer = ""

func complete() -> void:
	audio_right.play()
	await _animate_confirm()
	audio_pitagoras_head.play()
	SaveManager.is_pitagoras_free = true


func _button_confirm() -> void:
	if SaveManager.is_pitagoras_free:
		return
	if current_answer == answer:
		complete()
	else:
		error()

func _button_delete() -> void:
	if SaveManager.is_pitagoras_free:
		return
	current_answer = current_answer.left(current_answer.length() - 1)
	audio_button.play()

var fx_tween: Tween  # second tween for scale/shake running in parallel

func _kill_tweens() -> void:
	if tween and tween.is_valid():
		tween.kill()
	if fx_tween and fx_tween.is_valid():
		fx_tween.kill()

func _animate_confirm() -> void:
	_kill_tweens()
	current_answer_label.pivot_offset = current_answer_label.size / 2.0
	current_answer_label.modulate = Color.DARK_GREEN

	tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for i in 2:
		tween.tween_property(current_answer_label, "modulate:a", 0.15, 0.07)
		tween.tween_property(current_answer_label, "modulate:a", 1.0, 0.07)

	await tween.finished

func _animate_error() -> void:
	_kill_tweens()
	apply_shake(20.0)
	var origin_x := current_answer_label.position.x
	current_answer_label.modulate = Color.DARK_RED


	tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	for i in 3:
		tween.tween_property(current_answer_label, "modulate:a", 0.1, 0.06)
		tween.tween_property(current_answer_label, "modulate:a", 1.0, 0.06)

	fx_tween = create_tween().set_trans(Tween.TRANS_SINE)
	var amplitude := 12.0
	for i in 6:
		var direction := 1.0 if i % 2 == 0 else -1.0
		fx_tween.tween_property(current_answer_label, "position:x", origin_x + direction * amplitude, 0.04)
		amplitude *= 0.75
	fx_tween.tween_property(current_answer_label, "position:x", origin_x, 0.04)

	await tween.finished
	reset_color()

func reset_color() -> void:
	current_answer_label.modulate = Color.WHITE


func apply_shake(amount : float) -> void:
	shake_amount = amount
