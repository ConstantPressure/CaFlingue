extends Node3D

@onready var multiplayer_spawner: MultiplayerSpawner = $MultiplayerSpawner

func _ready() -> void:
	if not multiplayer.is_server():
		multiplayer_spawner.spawned.connect(_on_player_spawned)

func _on_player_spawned(player: Node):
	if player.name != str(multiplayer.get_unique_id()):
		return
	var p_input: Node = Node.new()
	var input_script = load("res://Scripts/Client/Player/player_input.gd")
	p_input.set_script(input_script)
	p_input.set_physics_process(true)
	player.add_child(p_input)
	Debug.message("player input script added for %s" % player.name)
