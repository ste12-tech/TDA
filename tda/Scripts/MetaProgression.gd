extends Node

const SAVE_PATH := "user://forge_save.cfg"

var total_essence: int = 0
var unlocks: Dictionary = {}

const COSTS := {"daggers": 60, "vigor": 40, "honed": 35, "swift": 30}
const NAMES := {
	"daggers": "Twin Fangs - unlock a 3rd weapon",
	"vigor": "Vigor - start with +25 max HP",
	"honed": "Honed Edge - start with +6 quick damage",
	"swift": "Fleet Boots - start with 8+ movement speed"
}
var audio_settings := {"master": 0.9, "sfx": 0.9, "music": 0.55}
