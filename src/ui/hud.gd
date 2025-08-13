extends Control
class_name Hud

@onready var dialogue = $PanelContainer/MarginContainer/Label

const MAIN_MENU = preload("res://src/scenes/main_menu.tscn")

@export var text_prefix = "[shake rate=10.0 level=2 connected =1]"
@export var text_suffix = "[/shake]"

var intro_dialogue := [
	"Oh man.... I must have dozed off...",
	" What time is it? Where is everyone?",
	"I guess I should head out too."
]

var dialogue_index := 0
var current_dialogue := intro_dialogue

func _ready():
	GameManager.hud = self
	await get_tree().create_timer(1.0).timeout
	show()
	dialogue.append_text(intro_dialogue.get(0))
	dialogue_index = 1

func _input(event):
	if event.is_action_pressed("interact"):
		_continue_dialogue(current_dialogue)

func _continue_dialogue(dialogue_array: Array):
	current_dialogue = dialogue_array
	if dialogue_index < current_dialogue.size():
		dialogue.clear()
		dialogue.append_text(text_prefix + dialogue_array.get(dialogue_index) + text_suffix)
		dialogue_index += 1
		
		
	else:
		if dialogue_array.get(dialogue_index-1) == "FIN":
			get_tree().change_scene_to_packed(MAIN_MENU)
			return
		current_dialogue = []
		hide()

func begin_dialogue(dialogue_array:Array):
	show()
	dialogue_index = 0
	dialogue.clear()
	dialogue.append_text(text_prefix + dialogue_array.get(dialogue_index) + text_suffix)
	_continue_dialogue(dialogue_array)
