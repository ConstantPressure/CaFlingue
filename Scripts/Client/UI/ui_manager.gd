extends Node
class_name UI

enum Scene { MAIN_MENU, CREATE_ROOM, IN_ROOM, LOADING, NONE }
const SCENES := {
	Scene.MAIN_MENU: preload("uid://dbgl74ojd13ij"),
	Scene.CREATE_ROOM: preload("uid://b7ac12gcuc0s8"),
	Scene.IN_ROOM: preload("uid://44vj0dmyo4j0"),
	Scene.LOADING: preload("uid://b1wvavo80ntvd"),
	Scene.NONE: null,
}

var current: Node

func switch_scene(scene: UI.Scene, data: Dictionary = {}) -> void:
	if current:
		current.queue_free()
	current = null
	if scene == UI.Scene.NONE:
		return
	current = UI.SCENES[scene].instantiate()
	if current.has_method("setup"):
		current.setup(data)
	if "switch_scene" in current:
		current.switch_scene.connect(switch_scene)
	add_child(current)
