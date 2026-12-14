extends Node

@onready var scene_mp := multiplayer as SceneMultiplayer
@onready var room_manager: Node = $"../RoomsManager"

var pending: Dictionary = {}
var players: Dictionary[int, PlayerInfo] = {}

func _ready() -> void:
	setup_scene_multiplayer()
	var peer := ENetMultiplayerPeer.new()
	var err: Error = peer.create_server(Globals.SERVER_PORT, Globals.MAX_CLIENT)
	if err:
		Debug.error(err, "could not create server")
		get_tree().quit()
		return

	Debug.message("peer server created")
	multiplayer.multiplayer_peer = peer
	multiplayer.connect("peer_connected", peer_connected)
	multiplayer.connect("peer_disconnected", peer_disconnected)
	(multiplayer as SceneMultiplayer).server_relay = false

func setup_scene_multiplayer() -> void:
	scene_mp.auth_callback = _on_auth_callback
	scene_mp.auth_timeout = 10.0
	scene_mp.peer_authentication_failed.connect(_on_auth_failed)
	SteamServer.validate_auth_ticket_response.connect(_on_steam_validated)

func _on_auth_callback(peer_id: int, data) -> void:
	var msg = bytes_to_var(data)
	if not (msg is Dictionary and msg.get("ticket") is PackedByteArray
		and msg.get("steam_id") is int and msg.get("steam_name") is String):
		scene_mp.disconnect_peer(peer_id)
		return
	var ticket: PackedByteArray = msg.get("ticket")
	var steam_id: int = msg.get("steam_id")
	var steam_name: String = msg.get("steam_name")
	
	if msg.get("debug") == true and OS.is_debug_build() \
		and "--allow-fake-auth" in OS.get_cmdline_user_args():
		debug_auth_through(peer_id, steam_name)
		return
	
	var r := SteamServer.beginAuthSession(ticket, ticket.size(), steam_id)
	if r != SteamServer.BEGIN_AUTH_SESSION_RESULT_OK:
		Debug.msg_error("ticket rejected locally: " + str(r))
		scene_mp.disconnect_peer(peer_id)
		return
	
	pending[steam_id] = {
		"peer": peer_id,
		"name": name,
		"steam_name": steam_name
	}

func debug_auth_through(peer_id: int, steam_name: String) -> void:
	Debug.message("Debug user(%d) validation" % peer_id)
	players[peer_id] = PlayerInfo.new(
		peer_id,
		peer_id,
		steam_name,
	)
	scene_mp.send_auth(peer_id, PackedByteArray([1]))
	scene_mp.complete_auth(peer_id)

func _on_auth_failed(id: int) -> void:
	Debug.msg_error("auth failed")

func _on_steam_validated(steam_id: int, response, owner_id: int) -> void:
	if not pending.has(steam_id):
		return
	
	var peer_id: int = pending[steam_id].get("peer")
	var steam_name: String = pending[steam_id].get("steam_name")
	pending.erase(steam_id)
	if response == SteamServer.AUTH_SESSION_RESPONSE_OK:
		Debug.message("Steam user(%d) validation" % steam_id)
		players[peer_id] = PlayerInfo.new(
			peer_id,
			steam_id,
			steam_name,
		)
		scene_mp.send_auth(peer_id, PackedByteArray([1]))
		scene_mp.complete_auth(peer_id)
	else:
		Debug.msg_error("Steam validation failed for user(%d)" % steam_id)
		scene_mp.disconnect_peer(peer_id)
		SteamServer.endAuthSession(steam_id)

func peer_connected(id) -> void:
	Debug.message("new player(%d)" % id)

func peer_disconnected(id) -> void:
	if players.has(id):
		room_manager.remove_player_from_room(id)
		SteamServer.endAuthSession(players[id].steam_id)
		players.erase(id)
		Debug.message("player(%d) disconnected" % id)
