class_name Room extends RefCounted

# GENERAL
var _id: int = -1
var _name: String = ""
var _owner_peer: int = -1

# LOBBY INFOS
var _players: Dictionary[int, PlayerInfo]
var _ready: Dictionary[int, bool] = {}
var _max_player: int = 4
var _state: RoomState = RoomState.WAITING

enum RoomState {
	WAITING,
	STARTING,
	IN_GAME,
	ENDED
}

# SETTINGS
var _map: String = ""
var _mode: Gamemode = Gamemode.FFA

enum Gamemode {
	DUEL,
	TEAM_DUEL,
	FFA
}

func _init(id: int, name: String, owner: PlayerInfo, max_player: int = 4, mode: Gamemode = Gamemode.FFA, map: String = ""):
	_id = id
	_name = name
	_owner_peer = owner.id()
	_max_player = max_player
	_mode = mode
	_map = map
	_players[owner.id()] = owner
	_ready[owner.id()] = false

func _player_room_info() -> Dictionary:
	var list: Dictionary
	for pid in _players:
		var owner: bool = false
		if _owner_peer == pid:
			owner = true
		list[pid] = {
			"id": pid,
			"name": _players[pid].name(),
			"ready": _ready[pid],
			"is_owner": owner,
		}
	return list

func to_dict() -> Dictionary:
	return {
		"id": _id,
		"name": _name,
		"players": _player_room_info(),
		"max_player": _max_player,
		"state": _state,
		"mode": _mode,
		"map": _map,
	}

func get_id() -> int:
	return _id

func get_map() -> String:
	return _map

func add_member(p_info: PlayerInfo) -> bool:
	if _players.size() >= _max_player:
		return false
	_players[p_info.id()] = p_info
	_ready[p_info.id()] = false
	return true

func remove_member(p_id: int) -> bool:
	_players.erase(p_id)
	_ready.erase(p_id)
	if _owner_peer == p_id:
		if _players.size() == 0:
			return true
		else:
			_owner_peer = _players.keys()[0]
	return false

func get_members() -> Dictionary[int, PlayerInfo]:
	return _players

func can_join() -> bool:
	if _state != RoomState.WAITING:
		return false
	if _players.size() >= _max_player:
		return false
	return true

func state() -> RoomState:
	return _state

func player_state(pid: int, s: bool) -> void:
	if _ready.has(pid):
		_ready[pid] = s

func is_owner(pid: int) -> bool:
	return pid == _owner_peer

func start_game() -> bool:
	for p in _ready:
		if not _ready[p]:
			return false
	_state = RoomState.STARTING
	return true
