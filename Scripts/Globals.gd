extends Node

# STEAM
var OWNED: bool = false
var ONLINE: bool = false
var STEAM_ID: int = 0
var STEAM_NAME: String = ""

# LOBBY
var DATA
var LOBBY_ID: int = 0
var LOBBY_MEMBERS: Array = []
var LOBBY_INVITE_ARG: bool = false


func _ready() -> void:
	var INIT: bool = Steam.steamInit()
	if !INIT:
		print("Failed to initialize Steam")
		get_tree().quit()
	
	ONLINE = Steam.loggedOn()
	STEAM_ID = Steam.getSteamID()
	STEAM_NAME = Steam.getPersonaName()
	OWNED = Steam.isSubscribed()
	
	if !OWNED:
		print("User dosen't own this game")
		get_tree().quit()
