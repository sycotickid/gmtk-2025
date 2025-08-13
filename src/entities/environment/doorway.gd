extends Switchable
class_name Doorway

#region Imports
const DOOR_OPEN = preload("res://assets/sfx/environment/door_open.ogg")
const DOOR_OPEN_2 = preload("res://assets/sfx/environment/door_open_2.ogg")
const DOOR_OPEN_3 = preload("res://assets/sfx/environment/door_open_3.ogg")
const door_open := [DOOR_OPEN, DOOR_OPEN_2, DOOR_OPEN_3]
const DOOR_CLOSED = preload("res://assets/sfx/environment/door_closed.ogg")
const DOOR_CLOSED_2 = preload("res://assets/sfx/environment/door_closed_2.ogg")
const door_close := [DOOR_CLOSED, DOOR_CLOSED_2]
const DOOR_LOCKED = preload("res://assets/sfx/environment/door_locked.ogg")
const DOOR_LOCKED_2 = preload("res://assets/sfx/environment/door_locked_2.ogg")
const door_locked := [DOOR_LOCKED, DOOR_LOCKED_2]
#endregion

enum DoorState {OPEN, CLOSED, LOCKED }

@onready var door = $door_frame/Door
@onready var door_collider: CollisionShape3D = $door_frame/Door/Door/StaticBody3D/DoorCollider
@onready var door_player = %DoorPlayer

@export var requires_key: bool
@export var forever_locked: bool

var door_tween: Tween
var is_near_door: bool

func _on_body_entered(body):
	if body is Player:
		is_near_door = true

func _on_body_exited(body):
	if body is Player:
		is_near_door = false

func handle_switch(_switch_state: bool):
	if forever_locked:
		return
	open_door()

func _input(event):
	if is_near_door:
		if Input.is_action_just_pressed("interact"):
			if forever_locked or (requires_key and !GameManager.has_key):
				play_door_sound(DoorState.LOCKED)
				return
			open_door()

func open_door():
	play_door_sound(DoorState.OPEN)
	door_collider.disabled = true
	door_tween = create_tween()
	door_tween.tween_property(door, "rotation_degrees", Vector3(0.0, 84.0, 0.0), 1)
	door_tween.set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(4.0).timeout
	close_door_after_delay()

func close_door_after_delay():
	door_tween = create_tween()
	door_tween.tween_property(door, "rotation_degrees", Vector3(0.0, 0, 0.0), 1)
	door_tween.set_ease(Tween.EASE_IN)
	await door_tween.finished
	play_door_sound(DoorState.CLOSED)
	door_collider.disabled = false

func play_door_sound(door_state:DoorState):
	var sound_library: Array
	match door_state:
		0: sound_library = door_open
		1: sound_library = door_close
		2: sound_library = door_locked
	
	door_player.stop()
	door_player.stream = sound_library.get(randi() % sound_library.size())
	door_player.play(0)
