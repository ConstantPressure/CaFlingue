extends Node

var tick: int = 0

func _physics_process(delta: float) -> void:
	if get_parent().name != str(multiplayer.get_unique_id()):
		return
	var direction: float = Input.get_action_strength("player_right") - Input.get_action_strength("player_left")
	var jump_pressed: bool = Input.is_action_just_pressed("player_up")
	GameRPC.send_input.rpc_id(1, direction, jump_pressed, tick)
	tick += 1
