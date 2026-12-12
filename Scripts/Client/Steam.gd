extends Node

# STEAM
var ONLINE: bool = false
var STEAM_ID: int = 0
var STEAM_NAME: String = ""

func _ready() -> void:
	var INIT: Dictionary = Steam.steamInitEx(480, true)
	if INIT['status'] != Steam.STEAM_API_INIT_RESULT_OK:
		Debug.msg_error("initializing Steam: " + INIT['verbal'])
		get_tree().quit()
	
	ONLINE = Steam.loggedOn()
	STEAM_ID = Steam.getSteamID()
	STEAM_NAME = Steam.getPersonaName()
