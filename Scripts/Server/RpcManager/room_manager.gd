extends Node

@onready var network: Node = $"../Network"
@onready var games: Node = $"../Games"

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

func _ready() -> void:
	RoomRPC.room_list_requested.connect(_on_room_list_requested)
	RoomRPC.create_room_requested.connect(_on_request_create_room)
	RoomRPC.join_room_requested.connect(_on_request_join_room)
	RoomRPC.leave_room_requested.connect(_on_request_leave_room)
	RoomRPC.set_ready_requested.connect(_on_request_set_ready)
	RoomRPC.start_game_requested.connect(_on_request_start_game)
	games.game_started.connect(_on_game_started)
	games.game_ended.connect(_on_game_ended)

func _on_room_list_requested(sender: int) -> void:
	if not network.players.has(sender):
		RoomRPC.send_room_error.rpc_id(sender, RoomError.UNKNOWN_PLAYER)
		return
	Debug.message("receive 'request_room_list' by %d" % sender)
	var r_list: Dictionary = {}
	for room_id in rooms.keys():
		r_list[room_id] = rooms[room_id].to_dict()
	RoomRPC.send_room_list.rpc_id(sender, r_list)

func _on_request_create_room(sender: int, settings: Dictionary) -> void:
	if not network.players.has(sender):
		RoomRPC.send_room_error.rpc_id(sender, RoomError.UNKNOWN_PLAYER)
		return
	Debug.message("receive 'request_create_room' by %d" % sender)
	
	if not (settings.get("name") is String and settings.get("max_player") is int and
		settings.get("mode") is int and settings.get("map") is String):
		Debug.msg_error("missing informations in room creation")
		RoomRPC.send_room_error.rpc_id(sender, RoomError.ROOM_SETTINGS_ERROR)
		return
	
	var player: PlayerInfo = network.players.get(sender)
	var r_id: int = _next_id()
	rooms[r_id] = Room.new(
		r_id,
		settings.get("name"),
		player,
		settings.get("max_player"),
		settings.get("mode"),
		settings.get("map"),
	)
	player.set_room(r_id)
	Debug.message("new room(%d) created" % r_id)
	RoomRPC.send_room_joined.rpc_id(sender, rooms[r_id].to_dict())

func _on_request_join_room(sender:int, room_id: int) -> void:
	if not network.players.has(sender):
		RoomRPC.send_room_error.rpc_id(sender, RoomError.UNKNOWN_PLAYER)
		return
	Debug.message("receive 'request_join_room' by %d" % sender)
	
	if not rooms.has(room_id):
		Debug.msg_error("room %d does not exist" % room_id)
		RoomRPC.send_room_error.rpc_id(sender, RoomError.ROOM_UNKNOWN)
		return
	var player: PlayerInfo = network.players.get(sender)
	var room: Room = rooms[room_id]
	if not room.can_join() or not room.add_member(player):
		Debug.msg_error("can't join room %d" % room_id)
		RoomRPC.send_room_error.rpc_id(sender, RoomError.ROOM_UNAVIABLE)
		return
	
	player.set_room(room_id)
	RoomRPC.send_room_joined.rpc_id(sender, room.to_dict())
	for m_id in room.get_members():
		RoomRPC.send_room_update.rpc_id(m_id, room.to_dict())

func _on_request_leave_room(sender: int) -> void:
	if remove_player_from_room(sender):
		RoomRPC.send_room_left.rpc_id(sender)

func remove_player_from_room(peer_id) -> bool:
	if not network.players.has(peer_id):
		RoomRPC.send_room_error.rpc_id(peer_id, RoomError.UNKNOWN_PLAYER)
		return false
	Debug.message("receive 'request_leave_room' by %d" % peer_id)
	
	var player: PlayerInfo = network.players.get(peer_id)
	var room_id: int = player.room_id()
	if not rooms.has(room_id):
		RoomRPC.send_room_error.rpc_id(peer_id, RoomError.PLAYER_ROOM_UNKNOWN)
		return false
	
	var room: Room = rooms[room_id]
	var empty_room: bool = room.remove_member(peer_id)
	if empty_room:
		rooms.erase(room_id)
		Debug.message("room %d removed as no player left" % room_id)
	else:
		for m_id in room.get_members():
			RoomRPC.send_room_update.rpc_id(m_id, room.to_dict())
	player.set_room(-1)
	if games.games.has(room_id):
		games.games[room_id].remove_player(peer_id)
	return true

func _on_request_set_ready(sender: int, value: bool) -> void:
	if not network.players.has(sender):
		RoomRPC.send_room_error.rpc_id(sender, RoomError.UNKNOWN_PLAYER)
		return
	Debug.message("receive 'request_set_ready' by %d" % sender)
	
	var player: PlayerInfo = network.players.get(sender)
	var room_id: int = player.room_id()
	if not rooms.has(room_id):
		RoomRPC.send_room_error.rpc_id(sender, RoomError.PLAYER_ROOM_UNKNOWN)
		return
	
	var room: Room = rooms[room_id]
	if not room.state() == Room.RoomState.WAITING:
		RoomRPC.send_room_error.rpc_id(sender, RoomError.ROOM_UNAVIABLE)
		return
	room.player_state(sender, value)
	for m_id in room.get_members():
		RoomRPC.send_room_update.rpc_id(m_id, room.to_dict())

func _on_request_start_game(sender: int) -> void:
	if not network.players.has(sender):
		RoomRPC.send_room_error.rpc_id(sender, RoomError.UNKNOWN_PLAYER)
		return
	Debug.message("receive 'request_start_game' by %d" % sender)
	
	var player: PlayerInfo = network.players.get(sender)
	var room_id: int = player.room_id()
	if not rooms.has(room_id):
		RoomRPC.send_room_error.rpc_id(sender, RoomError.PLAYER_ROOM_UNKNOWN)
		return
	
	var room: Room = rooms[room_id]
	if room.is_owner(sender) and room.start_game():
		Debug.message("starting room %d" % room_id)
		games.create_game(room.to_dict())

func _on_game_started(rid: int) -> void:
	if not rooms.has(rid):
		return
	rooms[rid]._state = Room.RoomState.IN_GAME

func _on_game_ended(rid: int) -> void:
	if not rooms.has(rid):
		return
	rooms[rid]._state = Room.RoomState.ENDED
