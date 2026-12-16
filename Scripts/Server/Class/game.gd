class_name Game extends RefCounted

# Scripts
const PlayerMovement = preload("uid://c26d0of7fhbum")

var id: int = -1
var map: String = ""
var players: Dictionary[int, Variant] = {}
var loads: Dictionary[int, bool] = {}

var game_node: SubViewport
var map_node: Node3D
var players_node: Node

var state: Game.State = State.LOADING

enum State {
	LOADING,
	RUNING,
	FINISHED
}

func _init(room: Dictionary) -> void:
	id = room["id"]
	players.assign(room["players"])
	map = room["map"]
	for pid in players:
		loads[pid] = false

func to_dict() -> Dictionary:
	return {
		"id": id,
		"map": map,
	}

func create_server_node() -> SubViewport:
	if state != State.LOADING:
		Debug.msg_error("game allready created")
		return null
	game_node = SubViewport.new()
	game_node.own_world_3d = true
	game_node.name = "Room_%d" % id
	game_node.render_target_update_mode = SubViewport.UPDATE_DISABLED
	
	if not Globals.MAPS.has(map):
		Debug.msg_error("unknown map '%s', can't create game" % map)
		return null
	map_node = Globals.MAPS[map].instantiate()
	players_node = map_node.get_node("Players")
	game_node.add_child(map_node)
	return game_node

func player_loaded(pid: int) -> bool:
	if not loads.has(pid):
		return false
	loads[pid] = true
	if state != State.LOADING:
		return false
	for ready in loads.values():
		if not ready:
			return false
	return true

func create_player(pid: int, spawn_point: int) -> void:
	var p_node: CharacterBody3D = Globals.CHARACTERS["default"].instantiate()
	p_node.name = str(pid)
	p_node.get_node("MultiplayerSynchronizer").add_visibility_filter(
		func(peer_id): return players.has(peer_id))
	var spawns := map_node.get_node("SpawnPoints").get_children()
	p_node.position = spawns[spawn_point % spawns.size()].position
	p_node.set_script(PlayerMovement)
	players_node.add_child(p_node)
	p_node.get_node("MultiplayerSynchronizer").update_visibility()

func player_input(sender: int, direction: float, jump_pressed: bool, tick: int) -> void:
	if not players.has(sender):
		return
	var p_node: CharacterBody3D = players_node.get_node(str(sender))
	if p_node == null:
		return	
	p_node.input_horizontal = clamp(direction, -1.0, 1.0)
	p_node.input_jump_pressed = p_node.input_jump_pressed or jump_pressed

func remove_player(pid: int) -> void:
	loads.erase(pid)
	players.erase(pid)
	var player := players_node.get_node_or_null("%s" % str(pid))
	if player != null:
		player.queue_free()
