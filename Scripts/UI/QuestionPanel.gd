extends Control

signal correct

var mode:int = 0
var idx:int = 0
var question
var timer:float = 0
var counter:int = 10
var x:int
var y:int
var tmap
var ghost
var fail_sound = preload("res://Sounds/sfx_sounds_error8.wav")
var correct_sound = preload("res://Sounds/sfx_sounds_fanfare3.wav")
var door_anim = preload("res://Scenes/animated_door.tscn")
var exit_anim = preload("res://Scenes/animated_exit.tscn")
var is_exit:bool = false
var wrong=false
var failed=false
var answered=false

func _ready() -> void:			
	$PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/time.text = str(counter)	
	
	if (mode == 1):
		# get a random question
		question = GameInstance.get_easy_rand_question()
	elif (mode == 2):
		# get a random question
		question = GameInstance.get_ghost_rand_question()

	# populate question, topic and choices
	$PanelContainer/MarginContainer/VBoxContainer/question.text = question["question"]
	$PanelContainer/MarginContainer/VBoxContainer/topic.text = question["topic"]
	$PanelContainer/MarginContainer/VBoxContainer/a1.text = question['choices'][0]["answer"]
	$PanelContainer/MarginContainer/VBoxContainer/a2.text = question['choices'][1]["answer"]
	$PanelContainer/MarginContainer/VBoxContainer/a3.text = question['choices'][2]["answer"]
	$PanelContainer/MarginContainer/VBoxContainer/a4.text = question['choices'][3]["answer"]

	GameInstance.paused = true
	_get_player().mute_sound()


func _process(delta: float) -> void:
	if answered:
		return
	timer += delta
	if timer > 1:
		timer = 0
		counter -= 1
		if counter > 0:
			$PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/time.text = str(counter)
		else:
			counter = 0
			$PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/time.text = str(counter)
			_on_timeout()


func _get_player():
	return get_parent().get_node("../player")


func _get_scene_info():
	return get_parent().get_node("../SceneInfo")


func _get_ui():
	return get_parent().get_node("../CanvasLayer/UI")


func _replace_tile_with_floor() -> void:
	if tmap:
		tmap.set_cell(Vector2i(x, y), 3, Vector2i(0, 0), 0)


func _spawn_animation():
	var anim
	if is_exit:
		anim = exit_anim.instantiate()
	else:
		anim = door_anim.instantiate()

	get_parent().get_parent().add_child(anim)
	if tmap:
		anim.global_position = tmap.to_global(tmap.map_to_local(Vector2i(x, y)))

	if is_exit:
		anim.connect("finished", Callable(_get_player(), "_exit_anim_end"))

	return anim


func _on_timeout() -> void:
	if answered:
		return
	answered = true
	$AudioStreamPlayer.stream = fail_sound
	if not $AudioStreamPlayer.playing:
		$AudioStreamPlayer.play()

	if mode == 1:
		# Keep the door/exit tile: the player can try again.
		failed = true
	else:
		print("Time out")
		# ghost mode, go back to start
		var player = _get_player()
		var start = _get_scene_info().Start
		player.position = start
		player.ToggleCollision(false)
		GameInstance.paused = false


func AnswerPressed(extra_arg_0: int) -> void:	
	if answered:
		return

	if question["choices"][extra_arg_0].correct == "yes":	
		#correct
		answered = true
		$AudioStreamPlayer.stream = correct_sound
		if not $AudioStreamPlayer.playing:			
			$AudioStreamPlayer.play()
		if mode == 1:
			# replace tile by floor and play the appropriate animation
			_replace_tile_with_floor()
			_spawn_animation()
			var scene_info = _get_scene_info()
			scene_info.SceneScore += 10

			# update score
			var score = scene_info.SceneScore + GameInstance.score
			_get_ui().set_score(score)

			# re-enable collision detection
			_get_player().ToggleCollision(false)
			return
		else:
			ghost.queue_free()
			GameInstance.SceneGhostsKilled += 1

		_get_scene_info().SceneScore += 10

		# update score
		var score = _get_scene_info().SceneScore + GameInstance.score
		_get_ui().set_score(score)

		# re-enable collision detection
		_get_player().ToggleCollision(false)
		emit_signal("correct")
		GameInstance.paused = false
	else:	#failed 
		answered = true
		failed = true
		wrong = true
		$AudioStreamPlayer.stream = fail_sound
		if not $AudioStreamPlayer.playing:			
			$AudioStreamPlayer.play()

		if mode == 1:
			# Keep the door/exit tile. Collision and pause are restored
			# when the failure sound finishes.
			pass
		else: 	# ghost mode		
			print("Wrong answer")
			var player = _get_player()
			var start = _get_scene_info().Start
			player.position = start
			player.ToggleCollision(false)
			ghost.queue_free()
			GameInstance.paused = false


func _on_UseKey_pressed() -> void:
	if answered:
		return
	if GameInstance.keys <= 0:
		return
	answered = true
	GameInstance.keys -= 1
	GameInstance.KeysUsed += 1
	_get_ui().set_keys(GameInstance.keys)
	if mode == 1:
		_replace_tile_with_floor()
		_spawn_animation()
		_get_player().ToggleCollision(false)
	else:
		ghost.queue_free()
		_get_player().ToggleCollision(false)
		GameInstance.paused = false
	queue_free()


func _on_AudioStreamPlayer_finished():
	if mode != 1 and wrong:
		_get_player().get_animator().start("teleport")
	if mode == 1 and failed:
		_get_player().ToggleCollision(false)
		GameInstance.paused = false
	queue_free()
