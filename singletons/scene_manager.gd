extends Node

enum Scene {
	Scenario1,
	MainMenu,
	DemoEnding
}

const SCENES : Dictionary[Scene, String] = {
	Scene.Scenario1 : "res://system/scenarios/scenario1/scenario1.tscn",
	Scene.MainMenu : "res://system/menus/main_menu.tscn",
	Scene.DemoEnding : "res://system/menus/demo_ending.tscn"
}

## LOADERS
const PASSWORD_LOCK : String = "uid://cus4jv10rtfk2"

var transition_layer : TransitionLayer
var scene_container : Node = null
var options_menu : OptionsMenu
var current_scene : Node = null

var inventory : Inventory = null

signal scene_changed(scene : Scene)


func register(_scene_container : Node, _transition_layer : TransitionLayer, _options_menu : OptionsMenu):
	scene_container = _scene_container
	transition_layer = _transition_layer
	options_menu = _options_menu

func register_inv(_inventory : Inventory):
	inventory = _inventory

func change_scene(scene: Scene, blink : bool = false) -> void:
	if scene_container == null or transition_layer == null:
		push_error("SceneManager: not registered yet.")
		return
	if not SCENES.has(scene):
		push_error("SceneManager: no UID mapped for scene %s." % Scene.keys()[scene])
		return

	if blink:
		await transition_layer.blink_in()
	else:
		await transition_layer.transition_in()
	SceneManager.options_menu.hide()

	if is_instance_valid(current_scene):
		scene_container.remove_child(current_scene)
		current_scene.queue_free()

	var new_scene: Node = load(SCENES[scene]).instantiate()
	scene_container.add_child(new_scene)
	current_scene = new_scene

	await get_tree().process_frame
	if blink:
		await transition_layer.blink_out()
	else:
		await transition_layer.transition_out()
	scene_changed.emit(scene)


## HELPER
func scene_name(scene: Scene) -> String:
	return Scene.keys()[scene]
