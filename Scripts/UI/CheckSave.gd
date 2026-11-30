extends Button


func _ready() -> void:
	if not FileAccess.file_exists("user://savedgame"):
		self.visible = false
