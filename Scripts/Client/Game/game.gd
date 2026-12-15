extends Node

func _ready() -> void:
	GameRPC.send_loading_completed.rpc_id(1)
