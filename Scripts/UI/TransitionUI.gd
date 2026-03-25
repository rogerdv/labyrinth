extends Control


var count = 0
var bonus = 0
var stop:bool = false
var player_icon = preload("res://Images/player_image.png")

func _ready() -> void:
#	MobileAds.initialize()
	GameInstance.KeysUsed += GameInstance.SceneKeysUsed
	GameInstance.BombsUsed += GameInstance.SceneBombsUsed
	GameInstance.GhostsKilled += GameInstance.SceneGhostsKilled
	$TextureProgressBar.value = GameInstance.time / GameInstance.MAXTIME * 100	
	if GameInstance.NextScene.find("victory",0)==-1:
		var st = GameInstance.NextScene.left(GameInstance.NextScene.length()-5)
		var num = st.right(st.length()-2)	
		get_node("MarginContainer/levels/"+num).texture = player_icon
	else:
		get_node("MarginContainer/levels/18").texture = player_icon
	


func _process(delta: float) -> void:
	if !stop:
		count += delta
		if count > 0.1:
			$AudioStreamPlayer.play()
			GameInstance.time -= 2
			if GameInstance.time <= 0:
				stop = true
				GameInstance.time = 0
			GameInstance.score += 4
			count = 0
			$HBoxContainer/val.text = String(GameInstance.score)
			var perc = GameInstance.time/GameInstance.MAXTIME*100
			$TextureProgressBar.value = perc
			


func _on_Button_pressed() -> void:
	#load next scene
	if stop:
		get_tree().change_scene_to_file(GameInstance.NextScene)
