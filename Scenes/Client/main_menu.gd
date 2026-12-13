extends Control

const STEAM_PRELOAD: PackedScene = preload("res://Scenes/Client/Setups/setup_steam.tscn")
const NETWORK_PRELOAD: PackedScene = preload("res://Scenes/Client/Setups/setup_network.tscn")

var steam: Node
var network: Node

func _ready() -> void:
	steam = STEAM_PRELOAD.instantiate()
	network = NETWORK_PRELOAD.instantiate()
	steam.connect("auth_ticket_ready", _on_ticket_ready)
	add_child(network)
	add_child(steam)

func _on_ticket_ready() -> void:
	network.connect_to_server(steam.get_auth_payload())

@rpc("authority", "call_remote", "reliable")
func receive_room_list() -> void:
	pass

@rpc("authority", "call_remote", "reliable")
func room_joined() -> void:
	pass

@rpc("authority", "call_remote", "reliable")
func room_update() -> void:
	pass

@rpc("authority", "call_remote", "reliable")
func room_left() -> void:
	pass

@rpc("authority", "call_remote", "reliable")
func room_error() -> void:
	pass
