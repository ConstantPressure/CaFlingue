extends Node

var _me: DebugId = DebugId.UNDEFINED
var _identifier: String = "UNDEFINED: "

enum DebugId {UNDEFINED, CLIENT, SERVER}

func iam(who: DebugId, id: int = 0) -> void:
	_me = who
	match _me:
		DebugId.UNDEFINED:
			_identifier = "UNDEFINED: "
		DebugId.SERVER:
			_identifier = "SERVER: "
		DebugId.CLIENT:
			_identifier = "CLIENT(" + str(id) + "): "

func error(err: Error, msg: String = "") -> void:
	print(_identifier, "error: ", msg, str(err))

func msg_error(msg: String) -> void:
	print(_identifier, "error: ", msg)

func message(msg: String) -> void:
	print(_identifier, msg)
