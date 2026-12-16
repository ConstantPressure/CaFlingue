extends Node

@onready var scene_mp := multiplayer as SceneMultiplayer

var _auth_payload: PackedByteArray

func connect_to_server(payload: PackedByteArray) -> void:
	Debug.message("connecting to server...")
	_auth_payload = payload
	setup_scene_multiplayer()
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var err: Error = peer.create_client("127.0.0.1", Globals.SERVER_PORT)
	if err:
		Debug.error(err, "could not create client")
		get_tree().quit()
		return
	
	Debug.iam(Debug.DebugId.CLIENT, peer.get_unique_id())
	multiplayer.multiplayer_peer = peer
	multiplayer.connect("connected_to_server", _on_connection_success)
	multiplayer.connect("connection_failed", _on_connection_failed)
	multiplayer.connect("server_disconnected", _on_server_disconnected)

func setup_scene_multiplayer() -> void:
	scene_mp.auth_callback = _on_auth_callback
	scene_mp.auth_timeout = 10.0
	scene_mp.peer_authenticating.connect(_on_peer_authenticating)
	scene_mp.peer_authentication_failed.connect(_on_auth_failed)

func _on_peer_authenticating(id: int) -> void:
	Debug.message("sending peer authentification")
	scene_mp.send_auth(1, _auth_payload)

func _on_auth_callback(id: int, data) -> void:
	if data == PackedByteArray([1]):
		Debug.message("completing auth with server...")
		scene_mp.complete_auth(1)
	else:
		Debug.msg_error("auth callback: wrong package received")

func _on_auth_failed(id: int) -> void:
	Debug.msg_error("auth failed")

func _on_connection_success() -> void:
	Debug.message("connection success")

func _on_connection_failed() -> void:
	Debug.msg_error("connection failed")

func _on_server_disconnected() -> void:
	Debug.message("server disconnected")
	multiplayer.multiplayer_peer = null
