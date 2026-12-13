extends Node

func _ready() -> void:
	if OS.has_feature("dedicated_server") or "--server" in OS.get_cmdline_user_args():
		Debug.iam(Debug.DebugId.SERVER)
		get_tree().change_scene_to_file.call_deferred("res://Scenes/Server/root.tscn")
	else:
		Debug.iam(Debug.DebugId.CLIENT)
		get_tree().change_scene_to_file.call_deferred("res://Scenes/Client/main_menu.tscn")
