extends Control

const JOYSTICK_RIGHT_X = 750
const JOYSTICK_Y = 385
const BUTTONS_LEFT_X = 30


func _ready() -> void:
	if not DisplayServer.is_touchscreen_available():
		$Sprite2D.visible=false
	else:
		if GameInstance.invert_control:
			$Sprite2D.position.x = JOYSTICK_RIGHT_X
			$Fire.position.x = BUTTONS_LEFT_X
			$Map.position.x  = BUTTONS_LEFT_X

func update_time(percent):
	$MarginContainer/Cont/MarginContainer/progress.value = percent

func set_score(score):
	$MarginContainer/Cont/Score.text = str(score)

func set_keys(keys):
	$MarginContainer/Cont/keys.text = str(keys)
	
func set_bombs(bombs):
	$MarginContainer/Cont/bombs.text = str(bombs)
	
func _on_Map_pressed() -> void:
	get_node("../../SceneInfo").display_map()

func ui_visible(toggle:bool):
	$Fire.visible = toggle
	$Map.visible = toggle
	$MarginContainer/Cont.visible = toggle
	if DisplayServer.is_touchscreen_available():
		$Sprite2D.visible = toggle

func _on_Fire_pressed() -> void:
	get_node("../../player").FireBomb()
	
func get_joystick():
	if DisplayServer.is_touchscreen_available():
		return $Sprite2D/TouchScreenButton
