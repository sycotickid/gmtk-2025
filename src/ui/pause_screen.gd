extends Control

func _on_resume_pressed():
	GameManager.handle_start()

func _on_options_pressed():
	print('Options not implemented!')

func _on_exit_pressed():
	get_tree().quit()
