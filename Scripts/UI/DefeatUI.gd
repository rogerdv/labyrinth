extends Control


# Declare member variables here. Examples:
# var a: int = 2
# var b: String = "text"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if GameInstance.old_mode:
		if FileAccess.file_exists("user://savedgame"):
			DirAccess.remove_absolute("user://savedgame")
		


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
#	pass


func _on_Button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
