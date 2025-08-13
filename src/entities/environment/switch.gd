extends Node3D
class_name Switch

#region Imports
const SWITCH_1: AudioStreamOggVorbis = preload("res://assets/sfx/environment/light_switch_1.ogg")
const SWITCH_2: AudioStreamOggVorbis = preload("res://assets/sfx/environment/light_switch_2.ogg")
const SWITCH_3: AudioStreamOggVorbis = preload("res://assets/sfx/environment/light_switch_3.ogg")
const SWITCH_4: AudioStreamOggVorbis = preload("res://assets/sfx/environment/light_switch_4.ogg")
var click_sounds := [SWITCH_1, SWITCH_2, SWITCH_3, SWITCH_4]
#endregion

@onready var switch = %Switch
@onready var audio_player = $AudioPlayer

@export var is_on := false
@export var on_rotation := 0.0
@export var off_rotation := 105.0
@export var connected_objects: Array[Switchable]

var is_near_switch: bool

func _ready():
	switch.rotation.x = on_rotation if is_on else off_rotation

func _on_body_entered(body):
	if body is Player:
		is_near_switch = true

func _on_body_exited(body):
	if body is Player:
		is_near_switch = false

func _input(event):
	if is_near_switch:
		if Input.is_action_just_pressed("interact"):
			flip_switch()
			for object in connected_objects:
				object.handle_switch(is_on)

func flip_switch():
	play_click()
	is_on = !is_on
	switch.rotation.x = on_rotation if is_on else off_rotation

func play_click():
	audio_player.stop()
	audio_player.stream = click_sounds.get(randi() % click_sounds.size())
	audio_player.play(0)
