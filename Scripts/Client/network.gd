extends Node


func _ready() -> void:
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var err: Error = peer.create_client("127.0.0.1", 8090)
	if err:
		Debug.error(err, "could not create client")
		get_tree().quit()
	
	Debug.iam(Debug.DebugId.CLIENT, peer.get_unique_id())
	multiplayer.multiplayer_peer = peer
	multiplayer.connect("connected_to_server", connection_success)
	multiplayer.connect("connection_failed", connection_failed)
	multiplayer.connect("server_disconnected", server_disconnected)

func connection_success() -> void:
	Debug.message("connection success")

func connection_failed() -> void:
	Debug.msg_error("connection failed")

func server_disconnected() -> void:
	Debug.message("server disconnected")
	multiplayer.multiplayer_peer = null
