extends Minigame

@onready var lock_container: HBoxContainer = $LockContainer

@export var scene : String
@export var answer : Array[int]
@export var starting_numbers : Array[int]
@onready var audio_box_button: AudioStreamPlayer = %AudioBoxButton
@onready var audio_box_open: AudioStreamPlayer = %AudioBoxOpen

signal unlocked

func _ready() -> void:
	for i in answer.size():
		var new_lock : PasswordLock = load(SceneManager.PASSWORD_LOCK).instantiate()
		if SaveManager.is_box_open: new_lock.current_number = answer[i]
		else: new_lock.current_number = starting_numbers[i]
		lock_container.add_child(new_lock)
		new_lock.connect("number_changed", _on_password_lock_number_changed)


func _on_password_lock_number_changed() -> void:
	audio_box_button.play()
	var current_lock : int = 0
	for i : PasswordLock in lock_container.get_children():
		if i.current_number == answer[current_lock]:
			current_lock += 1
		else:
			return
	if SaveManager.is_box_open:
		return
	unlocked.emit()
	audio_box_open.play()
	pass # Replace with function body.
