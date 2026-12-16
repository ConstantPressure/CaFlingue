extends Node

# CLIENT -> SERVER

signal loading_completed(sender: int)
signal player_input(sender: int, direction: float, jump_pressed: bool, tick: int)

@rpc("any_peer", "call_remote", "reliable")
func send_loading_completed() -> void:
	if not multiplayer.is_server(): return
	loading_completed.emit(multiplayer.get_remote_sender_id())

@rpc("any_peer", "call_remote", "unreliable_ordered")
func send_input(direction: float, jump_pressed: bool, tick: int) -> void:
	if not multiplayer.is_server(): return
	player_input.emit(multiplayer.get_remote_sender_id(), direction, jump_pressed, tick)

# SERVER -> CLIENT

signal game_start()
signal game_error(err: int)

@rpc("authority", "call_remote", "reliable")
func send_game_start() -> void:
	game_start.emit()

@rpc("authority", "call_remote", "reliable")
func send_game_error(err: int) -> void:
	game_error.emit(err)
