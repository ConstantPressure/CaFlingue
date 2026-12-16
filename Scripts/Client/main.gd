extends Node

const STEAM_PRELOAD: PackedScene = preload("res://Scenes/Client/Setups/setup_steam.tscn")
const NETWORK_PRELOAD: PackedScene = preload("res://Scenes/Client/Setups/setup_network.tscn")

var steam: Node
var network: Node

@onready var ui: Node = $UI

const MAIN_MENU = preload("uid://dbgl74ojd13ij")

func _ready() -> void:
	Debug.message("creating client...")
	steam = STEAM_PRELOAD.instantiate()
	network = NETWORK_PRELOAD.instantiate()
	steam.connect("auth_ticket_ready", _on_ticket_ready)
	add_child(network)
	add_child(steam)
	multiplayer.connected_to_server.connect(_on_connected)

func _on_ticket_ready() -> void:
	network.connect_to_server(steam.get_auth_payload())

func _on_connected() -> void:
	ui.switch_scene(UI.Scene.MAIN_MENU)
