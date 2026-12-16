extends Node

signal game_started(room_id: int)
signal game_ended(room_id: int)

@onready var network: Node = $"../Network"

var games: Dictionary[int, Game]

enum GameError {
	UNKNOWN_PLAYER,
	UNKNOWN_GAME,
}

func _ready() -> void:
	GameRPC.loading_completed.connect(_on_loading_completed)
	GameRPC.player_input.connect(_on_player_input)

func create_game(room: Dictionary) -> void:
	var game: Game = Game.new(room)
	var game_node: SubViewport = game.create_server_node()
	if game_node == null:
		Debug.msg_error("can't create game %d" % game.id)
		return
	get_tree().create_timer(15).timeout.connect(_on_load_timeout.bind(game.id))
	games[game.id] = game
	add_child(game_node)
	for p in game.players:
		RoomRPC.send_room_started.rpc_id(p, game.to_dict())

func _on_loading_completed(sender: int):
	if not network.players.has(sender):
		GameRPC.send_game_error.rpc_id(sender, GameError.UNKNOWN_PLAYER)
		return
	Debug.message("receive 'loading_completed' by %d" % sender)
	
	var player: PlayerInfo = network.players.get(sender)
	var room_id: int = player.room_id()
	if not games.has(room_id):
		GameRPC.send_game_error.rpc_id(sender, GameError.UNKNOWN_GAME)
		return
	
	var game: Game = games[room_id]
	if game.player_loaded(sender):
		Debug.message("every player ready")
		spawn_players(game.id)
		for pid in game.players:
			GameRPC.send_game_start.rpc_id(pid)
		game_started.emit(game.id)
		game.state = Game.State.RUNING
		Debug.message("game %d started" % room_id)

func spawn_players(game_id: int):
	var game: Game = games[game_id]
	var i: int = 0
	for pid in game.players:
		game.create_player(pid, i)
		i += 1

func _on_load_timeout(gid: int):
	if not games.has(gid):
		return
	if games[gid].state == Game.State.LOADING:
		for pid in games[gid].loads:
			if not games[gid].loads[pid]:
				Debug.message("loading timeout for %d Room_%d" % [pid, gid])
				RoomRPC.leave_room_requested.emit(pid)

func _on_player_input(sender: int, direction: float, jump_pressed: bool, tick: int) -> void:
	if not network.players.has(sender):
		GameRPC.send_game_error.rpc_id(sender, GameError.UNKNOWN_PLAYER)
		return

	var player: PlayerInfo = network.players.get(sender)
	var room_id: int = player.room_id()
	if not games.has(room_id):
		GameRPC.send_game_error.rpc_id(sender, GameError.UNKNOWN_GAME)
		return
	
	var game: Game = games[room_id]
	game.player_input(sender, direction, jump_pressed, tick)
