extends Switchable
class_name ToggleLight

@onready var light_tubes = $Light_3
@onready var audio_player: AudioStreamPlayer3D = $AudioPlayer
@onready var light: OmniLight3D = %OmniLight3D

@export var enabled_on_ready := true

func _ready():
	if not enabled_on_ready:
		set_light_state(enabled_on_ready)

func _process(delta):
	if light.visible:
		if not audio_player.playing:
			audio_player.play(0.0)
	else:
		audio_player.stop()

func handle_switch(switch_state: bool):
	set_light_state(switch_state)

func set_light_state(switch_state: bool):
	light.visible = switch_state
	(light_tubes.get_surface_override_material(0) as StandardMaterial3D).emission_enabled = switch_state
