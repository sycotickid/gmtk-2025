extends Node3D

#region Imports
const BUTTON_HOVER: AudioStreamOggVorbis = preload("res://assets/sfx/ui/button_hover.ogg")
const BUTTON_PRESSED = preload("res://assets/sfx/ui/button_pressed.ogg")
#endregion

const DEVELOP = preload("res://src/scenes/develop.tscn")

@onready var play_button: MeshInstance3D = $ComputerMonitor/PlayButton
@onready var exit_button: MeshInstance3D = $ComputerMonitor/ExitButton
@onready var music_audio_player: AudioStreamPlayer = $MusicAudioPlayer
@onready var ui_audio_player: AudioStreamPlayer = $UIAudioPlayer

@onready var fade_out: MeshInstance3D = $MainMenuCamera/FadeOut

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_play_pressed(camera, event: InputEvent, event_position, normal, shape_idx):
	if event.is_action_pressed("lmb"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		ui_play_pressed()
		var texture_alpha = (fade_out.get_surface_override_material(0) as StandardMaterial3D)
		var fade_out_tween = create_tween()
		fade_out_tween.tween_property(texture_alpha, "albedo_color", Color("black", 1.0), 2.0)
		await fade_out_tween.finished
		
		get_tree().change_scene_to_packed(DEVELOP)

func _on_play_hovered():
	(play_button.get_surface_override_material(0) as StandardMaterial3D).emission_energy_multiplier = 1.0
	ui_play_hover()

func _on_play_blur():
	(play_button.get_surface_override_material(0) as StandardMaterial3D).emission_energy_multiplier = 0.0

func _on_exit_pressed(camera, event, event_position, normal, shape_idx):
	if event.is_action_pressed("lmb"):
		get_tree().quit()

func _on_exit_hovered():
	(exit_button.get_surface_override_material(0) as StandardMaterial3D).emission_energy_multiplier = 1.0
	ui_play_hover()

func _on_exit_blur():
	(exit_button.get_surface_override_material(0) as StandardMaterial3D).emission_energy_multiplier = 0.0

func ui_play_pressed():
	ui_audio_player.volume_db = 0.0
	ui_audio_player.stream = BUTTON_PRESSED
	ui_audio_player.play(0)

func ui_play_hover():
	ui_audio_player.volume_db = -10.0
	ui_audio_player.stream = BUTTON_HOVER
	ui_audio_player.play(0)
