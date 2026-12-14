extends Control

# SCENES
const IN_ROOM = preload("uid://44vj0dmyo4j0")
const CREATE_ROOM = preload("uid://b7ac12gcuc0s8")

const ROOM_INFO = preload("uid://cot8w3awl45id")

@onready var room_list: VBoxContainer = $HBoxContainer/RoomList/Container


func _ready() -> void:
	RoomRPC.room_list.connect(_on_room_list_received)
	RoomRPC.room_joined.connect(_on_room_joined)
	RoomRPC.room_error.connect(_on_room_error)
	RoomRPC.request_room_list.rpc_id(1)

func _on_room_list_received(rooms: Dictionary) -> void:
	for r in room_list.get_children():
		r.queue_free()
	for r in rooms.values():
		var r_info: Button = ROOM_INFO.instantiate()
		r_info.text = "%s - %s [%d/%d]" % [
			r["name"],
			Room.Gamemode.keys()[r["mode"]],
			len(r["players"]), r["max_player"]
		]
		if (r["state"] != Room.RoomState.WAITING):
			r_info.disabled = true
		r_info.pressed.connect(join_room.bind(r["id"]))
		room_list.add_child(r_info)

func join_room(room_id: int) -> void:
	RoomRPC.request_join_room.rpc_id(1, room_id)

func _on_room_joined(room: Dictionary) -> void:
	var ir_scene: Control = IN_ROOM.instantiate()
	ir_scene.room_id = room["id"]
	ir_scene.room_name = room["name"]
	ir_scene.max_player = room["max_player"]
	ir_scene.players = room["players"]
	ir_scene.state = room["state"]
	ir_scene.mode = room["mode"]
	ir_scene.map_name = room["map"]
	Debug.message("joining room %d" % room["id"])
	get_tree().change_scene_to_node.call_deferred(ir_scene)

func _on_room_error(err_num: int) -> void:
	Debug.msg_error("room error %d" % err_num)

func _on_create_room_pressed() -> void:
	var croom: Control = CREATE_ROOM.instantiate()
	Debug.message("creating a room")
	get_tree().change_scene_to_node.call_deferred(croom)

func _on_refresh_list_pressed() -> void:
	Debug.message("sending 'request_room_list' to server")
	RoomRPC.request_room_list.rpc_id(1)

func _on_quit_pressed() -> void:
	Debug.message("exiting")
	get_tree().quit()
