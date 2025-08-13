extends Node3D
class_name LevelManager

#region Imports
const AMBIENT_CALM = preload("res://assets/sfx/background/ambient_calm.wav")
const AMBIENT_CITY = preload("res://assets/sfx/background/ambient_city.ogg")
const AMBIENT_INTENSE = preload("res://src/ui/ambient_intense.tres")
var ambient_tracks := [AMBIENT_INTENSE, AMBIENT_CALM, AMBIENT_CITY]
#endregion

@onready var background_player = $BackgroundPlayer

func _ready():
	background_player.finished.connect(_handle_song_finished)

func _handle_song_finished():
	background_player.stream = ambient_tracks.get(randi() % ambient_tracks.size())
	background_player.play(0)
