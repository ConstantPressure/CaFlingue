class_name Room extends RefCounted

# GENERAL
var _id: int = -1
var _name: String = ""
var _owner_peer: int = -1

# LOBBY INFOS
var _members: Array[int] = []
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


func _init(id: int, name: String, owner: int, max_player: int = 4, mode: Gamemode = Gamemode.FFA, map: String = ""):
	_id = id
	_name = name
	_max_player = max_player
	_mode = mode
	_map = map

func to_dict() -> Dictionary:
	return {
		"id": _id,
		"name": _name,
		"nb_players": _members.size(),
		"max_player": _max_player,
		"ready": _ready,
		"state": _state,
		"mode": _mode,
	}

func add_member(m_id: int) -> bool:
	if _members.size() >= _max_player:
		return false
	_members.append(m_id)
	_ready[m_id] = false
	return true

func remove_member(m_id: int) -> bool:
	_members.erase(m_id)
	_ready.erase(m_id)
	if _owner_peer == m_id:
		if _members.size() == 0:
			return true
		else:
			_owner_peer = _members[0]
	return false

func get_members() -> Array[int]:
	return _members

func can_join() -> bool:
	if _state != RoomState.WAITING:
		return false
	if _members.size() >= _max_player:
		return false
	return true

func state() -> RoomState:
	return _state

func player_state(pid: int, state: bool) -> void:
	if _ready.has(pid):
		_ready[pid] = state

func is_owner(pid: int) -> bool:
	return pid == _owner_peer

func start_game() -> bool:
	for p in _ready:
		if not _ready[p]:
			return false
	_state = RoomState.STARTING
	return true
