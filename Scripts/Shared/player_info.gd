class_name PlayerInfo extends RefCounted

var _id: int = -1

# STEAM
var _steam_id: int = -1
var _steam_name: String = ""

var _room_id: int = -1 

func _init(id_: int, steam_id: int, steam_name: String, room_id_: int = -1):
	_id = id_
	_steam_id = steam_id
	_steam_name = steam_name
	_room_id = room_id_

func id() -> int:
	return _id

func room_id() -> int:
	return _room_id

func set_room(r_id: int) -> void:
	_room_id = r_id

func name() -> String:
	return _steam_name
