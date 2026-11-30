extends Control

var plugin 

func _ready():	
	$PanelContainer/VBoxContainer2/HBoxContainer/old_mode.button_pressed = GameInstance.old_mode
	$PanelContainer/VBoxContainer2/HBoxContainer2/invert.button_pressed = GameInstance.invert_control
	
	if DisplayServer.is_touchscreen_available():
			OS.request_permissions()
	
	#var info = get_node("info")
	#info.text = "Database size "+str(GameInstance.easy.size())
	
	#if GameInstance.error != OK:
	#	info.text = OS.get_locale() + " Error loadig json " + str(GameInstance.error)
	#else:
	#	info.text = str(GameInstance.error) + ": No error, Database size " + str(GameInstance.ghost.size()) + " lang " + OS.get_locale()


func _on_newgame_pressed():
	GameInstance.score = 0
	GameInstance.BombsUsed = 0
	GameInstance.KeysUsed = 0
	GameInstance.GhostsKilled
	GameInstance.save_conf()
	get_tree().change_scene_to_file("res://Scenes/Intro.tscn")        


func _on_quit_pressed():
	GameInstance.save_conf()
	get_tree().quit()


func _on_continue_pressed() -> void:
	GameInstance.save_conf()
	GameInstance.LoadGame()


func _on_credits_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/credits.tscn")


func _on_instructions_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/Instructions.tscn")


func _on_old_mode_toggled(button_pressed: bool) -> void:
	GameInstance.old_mode=button_pressed


func _on_invert_toggled(button_pressed):
	GameInstance.invert_control=button_pressed


func _on_donate_pressed():
	get_tree().change_scene_to_file("res://Scenes/Donate.tscn")
