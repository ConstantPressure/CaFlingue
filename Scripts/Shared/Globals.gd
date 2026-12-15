extends Node

# SERVER
const SERVER_PORT: int = 8090
const MAX_CLIENT: int = 64

# NETWORK
const PROTOCOL_VERSION: String = "1.0.0"

# MAPS
const MAPS: Dictionary[String, PackedScene] = {
	"Map1": preload("uid://eluk4nftydh6")
}

# CHARACTERS
const CHARACTERS: Dictionary[String, PackedScene] = {
	"default": preload("uid://djfoi4xlulueq")
}
