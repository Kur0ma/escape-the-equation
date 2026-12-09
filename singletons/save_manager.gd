extends Node

const ITEM_COLLECT = preload("uid://gdn5hr8jl6dj")
const DOOR_OPEN = preload("uid://k46nruk6vp18")

@export var is_pitagoras_free : bool = false:
	set(value):
		is_pitagoras_free = value
		var_changed.emit("is_pitagoras_free", value)
@export var is_box_open : bool = false:
	set(value):
		is_box_open = value
		var_changed.emit("is_box_open", value)
@export var is_tablet_open : bool = false
@export var is_vault_open : bool = false:
	set(value):
		is_vault_open = value
		var_changed.emit("is_vault_open", value)
@export var has_blue_keycard : bool = false:
	set(value):
		has_blue_keycard = value
		AudioManager.play_sfx(ITEM_COLLECT)
@export var has_green_keycard : bool = false:
	set(value):
		has_green_keycard = value
		AudioManager.play_sfx(ITEM_COLLECT)
@export var has_yellow_keycard : bool = false:
	set(value):
		has_yellow_keycard = value
		AudioManager.play_sfx(ITEM_COLLECT)
@export var has_projector_lens : bool = false:
	set(value):
		has_projector_lens = value
		AudioManager.play_sfx(ITEM_COLLECT)
@export var has_used_projector_lens : bool = false:
	set(value):
		has_used_projector_lens = value
		var_changed.emit("has_used_projector_lens", value)

@export var has_used_yellow_keycard : bool = false
@export var has_used_blue_keycard : bool = false
@export var has_used_green_keycard : bool = false
@export var is_door_open : bool = false:
	set(value):
		is_door_open = value
		AudioManager.play_sfx(DOOR_OPEN)
		var_changed.emit("is_door_open", value)

signal var_changed(variable : String, value : bool)

### THIS IS JUST AN EXAMPLE
#func save_config() -> void:
	## Create new ConfigFile object.
	#var config = ConfigFile.new()
#
	## Store some values.
	#config.set_value("Player1", "player_name", "Steve")
	#config.set_value("Player1", "best_score", 10)
	#config.set_value("Player2", "player_name", "V3geta")
	#config.set_value("Player2", "best_score", 9001)
#
	## Save it to a file (overwrite if already exists).
	#config.save("user://scores.cfg")
#
#func load_config() -> void:
	#var score_data = {}
	#var config = ConfigFile.new()
#
	## Load data from a file.
	#var err = config.load("user://scores.cfg")
#
	## If the file didn't load, ignore it.
	#if err != OK:
		#return
#
	## Iterate over all sections.
	#for player in config.get_sections():
		## Fetch the data for each section.
		#var player_name = config.get_value(player, "player_name")
		#var player_score = config.get_value(player, "best_score")
		#score_data[player_name] = player_score
