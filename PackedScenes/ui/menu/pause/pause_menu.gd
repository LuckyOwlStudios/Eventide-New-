class_name PauseMenu
extends Control

func _ready() -> void:
	close()

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("close"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			open()
		else:
			close()

func open():
	show()
	mouse_filter = Control.MOUSE_FILTER_STOP
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func close():
	hide()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _on_resume_pressed() -> void:
	close()

func _on_options_pressed() -> void:
	print("WIP")

func _on_main_menu_pressed() -> void:
	get_tree().quit()

func _on_quit_game_pressed() -> void:
	get_tree().quit()
