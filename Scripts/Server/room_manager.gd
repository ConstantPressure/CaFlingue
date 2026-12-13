extends Node

@onready var network: Node = $"../Network"

var rooms: Dictionary[int, Room] = {}
var _last_room_id: int = 0

func _next_id() -> int:
	_last_room_id += 1
	return _last_room_id

enum RoomError {
	UNKNOWN_PLAYER,
	ROOM_SETTINGS_ERROR,
	ROOM_UNKNOWN,
	PLAYER_ROOM_UNKNOWN,
	ROOM_UNAVIABLE,
}

@rpc("any_peer", "call_remote", "reliable")
func request_room_list() -> void:
	var sender: int = multiplayer.get_remote_sender_id()
	if not network.players.has(sender):
		rpc_id(sender, "room_error", RoomError.UNKNOWN_PLAYER)
		return
	Debug.message("receive 'request_room_list' by %d" % sender)
	var room_list: Dictionary = {}
	for room_id in rooms.keys():
		room_list[room_id] = rooms[room_id].to_dict()
	rpc_id(sender, "receive_room_list", room_list)

@rpc("any_peer", "call_remote", "reliable")
func request_create_room(settings: Dictionary) -> void:
	var sender: int = multiplayer.get_remote_sender_id()
	if not network.players.has(sender):
		rpc_id(sender, "room_error", RoomError.UNKNOWN_PLAYER)
		return
	Debug.message("receive 'request_create_room' by %d" % sender)
	
	if not (settings.get("name") is String and settings.get("max_player") is int and
		settings.get("mode") is Room.Gamemode and settings.get("map") is String):
		Debug.msg_error("missing informations in room creation")
		rpc_id(sender, "room_error", RoomError.ROOM_SETTINGS_ERROR)
		return
	
	var r_id: int = _next_id()
	rooms[r_id] = Room.new(
		r_id,
		settings.get("name"),
		sender,
		settings.get("max_player"),
		settings.get("mode"),
		settings.get("map"),
	)
	Debug.message("new room(%d) created" % r_id)
	rpc_id(sender, "room_joined", rooms[r_id].to_dict())

@rpc("any_peer", "call_remote", "reliable")
func request_join_room(room_id: int) -> void:
	var sender: int = multiplayer.get_remote_sender_id()
	if not network.players.has(sender):
		rpc_id(sender, "room_error", RoomError.UNKNOWN_PLAYER)
		return
	Debug.message("receive 'request_join_room' by %d" % sender)
	
	if not rooms.has(room_id):
		Debug.msg_error("room %d does not exist" % room_id)
		rpc_id(sender, "room_error", RoomError.ROOM_UNKNOWN)
		return
	var room: Room = rooms[room_id]
	if not room.can_join() and not room.add_member(sender):
		Debug.msg_error("can't join room %d" % room_id)
		rpc_id(sender, "room_error", RoomError.ROOM_UNAVIABLE)
		return
	
	rpc_id(sender, "room_joined", room.to_dict())
	for m_id in room.get_members():
		rpc_id(m_id, "room_update", room.to_dict())

@rpc("any_peer", "call_remote", "reliable")
func request_leave_room() -> void:
	var sender: int = multiplayer.get_remote_sender_id()
	if remove_player_from_room(sender):
		rpc_id(sender, "room_left")

func remove_player_from_room(peer_id) -> bool:
	if not network.players.has(peer_id):
		rpc_id(peer_id, "room_error", RoomError.UNKNOWN_PLAYER)
		return false
	Debug.message("receive 'request_leave_room' by %d" % peer_id)
	
	var player: Player = network.players.get(peer_id)
	var room_id: int = player.room_id()
	if not rooms.has(room_id):
		rpc_id(peer_id, "room_error", RoomError.PLAYER_ROOM_UNKNOWN)
		return false
	
	var room: Room = rooms[room_id]
	var empty_room: bool = room.remove_member(peer_id)
	if empty_room:
		rooms.erase(room_id)
		Debug.message("room %d removed as no player left" % room_id)
	else:
		for m_id in room.get_members():
			rpc_id(m_id, "room_update", room.to_dict())
	return true

@rpc("any_peer", "call_remote", "reliable")
func request_set_ready(value: bool) -> void:
	var sender: int = multiplayer.get_remote_sender_id()
	if not network.players.has(sender):
		rpc_id(sender, "room_error", RoomError.UNKNOWN_PLAYER)
		return
	Debug.message("receive 'request_set_ready' by %d" % sender)
	
	var player: Player = network.players.get(sender)
	var room_id: int = player.room_id()
	if not rooms.has(room_id):
		rpc_id(sender, "room_error", RoomError.PLAYER_ROOM_UNKNOWN)
		return
	
	var room: Room = rooms[room_id]
	if not room.state() == Room.RoomState.WAITING:
		rpc_id(sender, "room_error", RoomError.ROOM_UNAVIABLE)
		return
	room.player_state(sender, value)
	for m_id in room.get_members():
		rpc_id(m_id, "room_update", room.to_dict())

@rpc("any_peer", "call_remote", "reliable")
func request_start_game() -> void:
	var sender: int = multiplayer.get_remote_sender_id()
	if not network.players.has(sender):
		rpc_id(sender, "room_error", RoomError.UNKNOWN_PLAYER)
		return
	Debug.message("receive 'request_start_game' by %d" % sender)
	
	var player: Player = network.players.get(sender)
	var room_id: int = player.room_id()
	if not rooms.has(room_id):
		rpc_id(sender, "room_error", RoomError.PLAYER_ROOM_UNKNOWN)
		return
	
	var room: Room = rooms[room_id]
	if room.is_owner(sender) and room.start_game():
		Debug.message("starting room %d" % room_id)
