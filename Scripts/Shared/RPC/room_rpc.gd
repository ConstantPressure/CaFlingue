extends Node

# CLIENT -> SERVER

signal room_list_requested(sender: int)
signal create_room_requested(sender: int, settings: Dictionary)
signal join_room_requested(sender: int, room_id: int)
signal leave_room_requested(sender: int)
signal set_ready_requested(sender: int, value: bool)
signal start_game_requested(sender: int)

@rpc("any_peer", "call_remote", "reliable")
func request_room_list() -> void:
	if not multiplayer.is_server(): return
	room_list_requested.emit(multiplayer.get_remote_sender_id())

@rpc("any_peer", "call_remote", "reliable")
func request_create_room(settings: Dictionary) -> void:
	if not multiplayer.is_server(): return
	create_room_requested.emit(multiplayer.get_remote_sender_id(), settings)

@rpc("any_peer", "call_remote", "reliable")
func request_join_room(room_id: int) -> void:
	if not multiplayer.is_server(): return
	join_room_requested.emit(multiplayer.get_remote_sender_id(), room_id)

@rpc("any_peer", "call_remote", "reliable")
func request_leave_room() -> void:
	if not multiplayer.is_server(): return
	leave_room_requested.emit(multiplayer.get_remote_sender_id())

@rpc("any_peer", "call_remote", "reliable")
func request_set_ready(value: bool) -> void:
	if not multiplayer.is_server(): return
	set_ready_requested.emit(multiplayer.get_remote_sender_id(), value)

@rpc("any_peer", "call_remote", "reliable")
func request_start_game() -> void:
	if not multiplayer.is_server(): return
	start_game_requested.emit(multiplayer.get_remote_sender_id())

# SERVER -> CLIENT

signal room_list(rooms: Dictionary)
signal room_joined(room: Dictionary)
signal room_update(room: Dictionary)
signal room_left()
signal room_error(err: int)
signal room_start_game(room: Dictionary)

@rpc("authority", "call_remote", "reliable")
func send_room_list(rooms: Dictionary) -> void:
	room_list.emit(rooms)

@rpc("authority", "call_remote", "reliable")
func send_room_joined(room: Dictionary) -> void:
	room_joined.emit(room)

@rpc("authority", "call_remote", "reliable")
func send_room_update(room: Dictionary) -> void:
	room_update.emit(room)

@rpc("authority", "call_remote", "reliable")
func send_room_left() -> void:
	room_left.emit()

@rpc("authority", "call_remote", "reliable")
func send_room_started(game: Dictionary) -> void:
	room_start_game.emit(game)

@rpc("authority", "call_remote", "reliable")
func send_room_error(err: int) -> void:
	room_error.emit(err)
