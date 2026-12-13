extends Node

signal auth_ticket_ready

var ONLINE: bool = false
var STEAM_ID: int = 0
var STEAM_NAME: String = ""
var DEBUG_CLIENT: bool = false

var AUTH_TICKET: Dictionary

func _ready() -> void:
	Debug.message("setting up Steam")
	var INIT: Dictionary = Steam.steamInitEx(480, true)
	if INIT['status'] != Steam.STEAM_API_INIT_RESULT_OK:
		Debug.msg_error("initializing Steam: " + INIT['verbal'])
		get_tree().quit()
		return
	
	ONLINE = Steam.loggedOn()
	STEAM_ID = Steam.getSteamID()
	STEAM_NAME = Steam.getPersonaName()

	Debug.message("asking auth ticket")
	if "--fake-auth" in OS.get_cmdline_user_args():
		STEAM_NAME += "_fake"
		DEBUG_CLIENT = true
		AUTH_TICKET['buffer'] = PackedByteArray([1])
		auth_ticket_ready.emit.call_deferred()
	else:
		Steam.connect("get_auth_session_ticket_response", _on_ticket_resp)
		AUTH_TICKET = Steam.getAuthSessionTicket()

func get_auth_payload() -> PackedByteArray:
	var payload := var_to_bytes({
		"v": Globals.PROTOCOL_VERSION,
		"steam_id": STEAM_ID,
		"steam_name": STEAM_NAME,
		"ticket": AUTH_TICKET['buffer'],
		"debug": DEBUG_CLIENT
	})
	return payload

func cancel_ticket() -> void:
	if DEBUG_CLIENT:
		return
	Steam.cancelAuthTicket(AUTH_TICKET["id"])
	Debug.message("ticket canceled")

func _on_ticket_resp(ticket_id: int, result: int) -> void:
	if ticket_id != AUTH_TICKET["id"]:
		return
	Debug.message("auth ticket session received")
	if result != Steam.RESULT_OK:
		Debug.msg_error("ticket refused by Steam: " + str(result))
		return
	auth_ticket_ready.emit()
	Debug.message("ticket ready and sent")
