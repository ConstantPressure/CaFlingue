extends Control

signal switch_scene(scene: int, data: Dictionary)

@onready var room_name: LineEdit = $HBoxContainer/Settings/Name
@onready var max_player: SpinBox = $HBoxContainer/Settings/HBoxContainer/MaxPlayer
@onready var gamemode: OptionButton = $HBoxContainer/Settings/Gamemode
@onready var map: OptionButton = $HBoxContainer/Settings/Map

func _ready() -> void:
	RoomRPC.room_joined.connect(_on_room_joined)
	RoomRPC.room_error.connect(_on_room_error)

func get_mode(id: int) -> Room.Gamemode:
	match id:
		0: return Room.Gamemode.DUEL
		1: return Room.Gamemode.TEAM_DUEL
		2: return Room.Gamemode.FFA
	return Room.Gamemode.FFA

func _on_create_pressed() -> void:
	Debug.message("creating room")
	if room_name.text.is_empty():
		return
	var settings: Dictionary = {
		"name": room_name.text,
		"max_player": int(max_player.value),
		"mode": get_mode(gamemode.get_selected_id()),
		"map": map.get_item_text(map.selected)
	}
	print(settings["name"], settings["max_player"], settings["mode"], settings["map"])
	RoomRPC.request_create_room.rpc_id(1, settings)

func _on_room_joined(room: Dictionary) -> void:
	Debug.message("joining room %d" % room["id"])
	switch_scene.emit(UI.Scene.IN_ROOM, room)

func _on_room_error(err_num: int) -> void:
	Debug.msg_error("room error %d" % err_num)

func _on_back_pressed() -> void:
	switch_scene.emit(UI.Scene.MAIN_MENU)
