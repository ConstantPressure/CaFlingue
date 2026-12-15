extends Control

signal switch_scene(scene: int, data: Dictionary)

var room_id: int = -1
var room_name: String = ""
var max_player: int = -1
var players: Dictionary = {}
var state: Room.RoomState = Room.RoomState.WAITING
var mode: Room.Gamemode = Room.Gamemode.FFA
var map_name: String = ""
var p_ready: bool = false

const PLAYER_INFO = preload("uid://bfestmi3yyaah")

@onready var room_name_label: Label = $VBoxContainer/RoomInfos/Name
@onready var infos: Label = $VBoxContainer/RoomInfos/Infos
@onready var player_list: VBoxContainer = $VBoxContainer/HBoxContainer/PlayerList

func setup(data: Dictionary):
	room_id = data["id"]
	room_name = data["name"]
	max_player = data["max_player"]
	players = data["players"]
	state = data["state"]
	mode = data["mode"]
	map_name = data["map"]

func _ready() -> void:
	RoomRPC.room_update.connect(_on_room_update)
	RoomRPC.room_left.connect(_on_room_left)
	RoomRPC.room_start_game.connect(_on_room_started_game)
	RoomRPC.room_error.connect(_on_room_error)
	update_ui()

func update_ui() -> void:
	room_name_label.text = room_name
	infos.text = "Mode:%s - Map:%s - [%d/%d]" % [
		Room.Gamemode.keys()[mode],
		map_name,
		len(players), max_player
	]
	for p in player_list.get_children():
		p.queue_free()
	for p in players:
		var p_info: Control = PLAYER_INFO.instantiate()
		p_info.get_node("Name").text = players[p]["name"]
		if players[p]["ready"]:
			p_info.get_node("Ready").set_color(Color(0, 1, 0, 1))
			p_info.get_node("Ready/State").text = "Ready"
		else:
			p_info.get_node("Ready").set_color(Color(1, 0, 0, 1))
			p_info.get_node("Ready/State").text = "Not Ready"
		player_list.add_child(p_info)

func _on_room_update(room: Dictionary) -> void:
	room_id = room["id"]
	room_name = room["name"]
	max_player = room["max_player"]
	players = room["players"]
	state = room["state"]
	mode = room["mode"]
	map_name = room["map"]
	update_ui()

func _on_room_left() -> void:
	switch_scene.emit(UI.Scene.MAIN_MENU)

func _on_room_error(err_num: int) -> void:
	Debug.msg_error("room error %d" % err_num)

func _on_back_pressed() -> void:
	RoomRPC.request_leave_room.rpc_id(1)

func _on_ready_pressed() -> void:
	p_ready = !p_ready
	RoomRPC.request_set_ready.rpc_id(1, p_ready)

func _on_start_game_pressed() -> void:
	for p in players:
		if not players[p]["ready"]:
			return
	RoomRPC.request_start_game.rpc_id(1)

func _on_room_started_game(game: Dictionary) -> void:
	switch_scene.emit(UI.Scene.LOADING, game)
