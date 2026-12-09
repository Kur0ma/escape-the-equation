extends Minigame

@onready var audio_electric_zap: AudioStreamPlayer = %AudioElectricZap
@onready var energy_charge: AudioStreamPlayer = %EnergyCharge

@onready var interactable_blue: Interactable = %InteractableBlue
@onready var interactable_green: Interactable = %InteractableGreen
@onready var interactable_yellow: Interactable = %InteractableYellow

@onready var green_light: ColorRect = %GreenLight
@onready var green_light_2: ColorRect = %GreenLight2
@onready var blue_light: ColorRect = %BlueLight
@onready var blue_light_2: ColorRect = %BlueLight2
@onready var yellow_light: ColorRect = %YellowLight
@onready var yellow_light_2: ColorRect = %YellowLight2

@onready var yellow_electric: ColorRect = %YellowElectric
@onready var green_electric: ColorRect = %GreenElectric
@onready var blue_electric: ColorRect = %BlueElectric

@export var electric_arc_duration: float = 0.5
@export var light_activation_duration: float = 1.5

func _ready() -> void:
	interactable_green.disabled = SaveManager.has_used_green_keycard
	interactable_yellow.disabled = SaveManager.has_used_yellow_keycard
	interactable_blue.disabled = SaveManager.has_used_blue_keycard
	

	yellow_electric.visible = false
	green_electric.visible = false
	blue_electric.visible = false
	

	_set_lights_instant([green_light, green_light_2], SaveManager.has_used_green_keycard)
	_set_lights_instant([yellow_light, yellow_light_2], SaveManager.has_used_yellow_keycard)
	_set_lights_instant([blue_light, blue_light_2], SaveManager.has_used_blue_keycard)


func _on_interactable_yellow_interacted(item: Item) -> void:
	if item == null:
		return
	if item.id == &"keycard_yellow":
		SaveManager.has_used_yellow_keycard = true
		scenario.yellow_manager.visible = true
		scenario.inventory.remove_item_by_id(&"keycard_yellow")
		interactable_yellow.disabled = true
		_trigger_sequence(yellow_electric, [yellow_light, yellow_light_2])


func _on_interactable_green_interacted(item: Item) -> void:
	if item == null:
		return
	if item.id == &"keycard_green":
		SaveManager.has_used_green_keycard = true
		scenario.green_manager.visible = true
		scenario.inventory.remove_item_by_id(&"keycard_green")
		interactable_green.disabled = true
		_trigger_sequence(green_electric, [green_light, green_light_2])


func _on_interactable_blue_interacted(item: Item) -> void:
	if item == null:
		return
	if item.id == &"keycard_blue":
		SaveManager.has_used_blue_keycard = true
		scenario.blue_manager.visible = true
		scenario.inventory.remove_item_by_id(&"keycard_blue")
		interactable_blue.disabled = true
		_trigger_sequence(blue_electric, [blue_light, blue_light_2])


func _trigger_sequence(electric_rect: ColorRect, lights: Array[ColorRect]) -> void:
	var mat := electric_rect.material as ShaderMaterial
	mat.set_shader_parameter("aspect", electric_rect.size.x / electric_rect.size.y)
	mat.set_shader_parameter("strength", 1.0)
	audio_electric_zap.play()
	electric_rect.visible = true

	var tw := create_tween()
	tw.tween_interval(electric_arc_duration * 0.6)
	tw.tween_property(mat, "shader_parameter/strength", 0.0, electric_arc_duration * 0.4)
	await tw.finished

	electric_rect.visible = false
	_activate_lights(lights)


func _activate_lights(lights: Array[ColorRect]) -> void:
	energy_charge.play()
	var tween := create_tween().set_parallel(true)
	for light in lights:
		var mat := light.material as ShaderMaterial
		if mat:
			tween.tween_property(mat, "shader_parameter/activation", 1.0, light_activation_duration).from(0.0)
	if SaveManager.has_used_yellow_keycard and SaveManager.has_used_green_keycard\
	and SaveManager.has_used_blue_keycard:
		SaveManager.is_door_open = true


func _set_lights_instant(lights: Array[ColorRect], is_on: bool) -> void:
	var target_value := 1.0 if is_on else 0.0
	for light in lights:
		var mat := light.material as ShaderMaterial
		if mat:
			mat.set_shader_parameter("activation", target_value)
