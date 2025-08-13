extends Node

const PAUSE_SCREEN = preload("res://src/ui/pause_screen.tscn")

#Player ability flags
var can_jump := false
var has_key := false
var can_double_jump := false
var has_flashlight := false
var can_crouch := false

var player: Player
var pause_screen: Control
var hud: Control

var debug_all_powers := true

func _ready():
	if debug_all_powers:
		can_jump = true
		has_key = true
		can_double_jump = true
		has_flashlight = true
		can_crouch = true
	
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_init_ui()

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		if player:
			handle_start()

func handle_start():
		if pause_screen.visible:
			pause_screen.visible = false
			handle_resume()
		else:
			pause_screen.visible = true
			handle_pause()

func handle_pause():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true

func handle_resume():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = false

func _init_ui():
	pause_screen = PAUSE_SCREEN.instantiate()
	pause_screen.visible = false
	get_tree().root.add_child.call_deferred(pause_screen)
