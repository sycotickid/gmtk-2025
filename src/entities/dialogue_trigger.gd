extends Area3D

@export var dialogue_array : Array[String]

var has_been_triggered := false

func _on_body_entered(body):
	if body is Player and not has_been_triggered:
		has_been_triggered = true
		GameManager.hud.begin_dialogue(dialogue_array)
