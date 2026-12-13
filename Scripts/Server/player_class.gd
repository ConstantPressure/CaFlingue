class_name Player extends RefCounted

var _id: int = -1

# STEAM
var _steam_id: int = -1
var _steam_name: String = ""

var _room_id: int = -1 

func _init(id: int, steam_id: int, steam_name: String, room_id: int = -1):
	_id = id
	_steam_id = steam_id
	_steam_name = steam_name
	_room_id = room_id

func id() -> int:
	return _id

func room_id() -> int:
	return _room_id
