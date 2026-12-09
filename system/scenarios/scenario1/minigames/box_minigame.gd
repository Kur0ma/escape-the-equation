extends Minigame



func _on_lock_puzzle_unlocked() -> void:
	SaveManager.is_box_open = true
