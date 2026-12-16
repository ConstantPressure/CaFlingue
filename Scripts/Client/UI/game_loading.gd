extends Control

signal switch_scene(scene: int, data: Dictionary)

const GAME = preload("uid://gveokdcc61eu")

var game_info: Dictionary = {}
var game_node: Node

func setup(data: Dictionary) -> void:
	game_info = data

func _ready() -> void:
	GameRPC.game_start.connect(_on_game_start)
	GameRPC.game_error.connect(_on_game_error)
	if (not game_info.get("id") is int) or (not game_info.get("map") is String):
		Debug.msg_error("game data is wrong")
		return
	create_game()

func create_game():
	game_node = GAME.instantiate()
	game_node.name = "Room_%d" % game_info["id"]
	
	if not Globals.MAPS[game_info["map"]].can_instantiate():
		Debug.msg_error("unknown map '%s', can't create game" % game_info["map"])
		return
	var map_node: Node3D = Globals.MAPS[game_info["map"]].instantiate()
	game_node.add_child(map_node)
	get_node("/root/Main/Games").add_child(game_node)

func _on_game_start():
	queue_free()

func _on_game_error(err: int):
	Debug.msg_error("game error %d" % err)
	switch_scene.emit(UI.Scene.MAIN_MENU)
