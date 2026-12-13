extends Node

func _ready() -> void:
	var INIT: Dictionary = SteamServer.serverInitEx(
		"127.0.0.1",
		Globals.SERVER_PORT, 8091,
		SteamServer.SERVER_MODE_AUTHENTICATION,
		"1.0.0"
	)
	
	if INIT['status'] != SteamServer.STEAM_API_INIT_RESULT_OK:
		Debug.msg_error("initializing Steam: " + INIT['verbal'])
		get_tree().quit()
		return
	
	SteamServer.setModDir("ca-flingue")
	SteamServer.setProduct("ca-flingue")
	SteamServer.setGameDescription("Ça Flingue")
	SteamServer.setMaxPlayerCount(Globals.MAX_CLIENT)
	SteamServer.setDedicatedServer(true)
	
	SteamServer.logOnAnonymous() # for devs. change to SteamServer.logOn(token) for prod
	SteamServer.connect("server_connected", _server_connected)
	SteamServer.connect("server_connect_failure", _server_connect_failure)
	SteamServer.connect("server_disconnected", _server_disconnected)
	Debug.message("steam setup done wait for connection...")

func _process(delta: float) -> void:
	SteamServer.run_callbacks()

func _server_connected() -> void:
	Debug.message("steam server connected")
	SteamServer.setServerName("ca-flingue-server")
	SteamServer.setMapName("lobby")
	SteamServer.setMaxPlayerCount(64)
	SteamServer.setGameTags("dev")
	SteamServer.setAdvertiseServerActive(true)

func _server_connect_failure(result, retrying) -> void:
	Debug.msg_error("server failed")

func _server_disconnected(result) -> void:
	Debug.message("server is disconnecting")
