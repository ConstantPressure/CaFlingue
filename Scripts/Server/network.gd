extends Node


func _ready() -> void:
	var peer := ENetMultiplayerPeer.new()
	var err: Error = peer.create_server(8090, 4)
	if err:
		Debug.error(err, "could not create server")
		get_tree().quit()
	Debug.message("peer server created")
	multiplayer.multiplayer_peer = peer
	multiplayer.connect("peer_connected", peer_connected)
	multiplayer.connect("peer_disconnected", peer_disconnected)
	(multiplayer as SceneMultiplayer).server_relay = false

func peer_connected(id) -> void:
	Debug.message("new peer: " + str(id))

func peer_disconnected(id) -> void:
	Debug.message("peer left: " + str(id))
