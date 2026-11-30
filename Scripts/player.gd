extends CharacterBody2D


@onready var joystick = get_parent().get_node("CanvasLayer/UI").get_joystick()
@onready var anim_mode = $AnimationTree.get("parameters/playback")
@onready var stream_player = $AudioStreamPlayer2D

const bomb = preload("res://Scenes/bomb_projectile.tscn")
var exit_anim = preload("res://Scenes/animated_exit.tscn")
var vec:Vector2
var steps = preload("res://Sounds/stepstone_1.wav")
var map_mode:bool = false
var counter = 0
var last_vector = Vector2(1,0)	#last movement vector

var dir_vec= Vector2(0,0) 	#direction vector for keyboard based movement

signal animation_finished

func _ready():	
	pass

func get_animator():
	return anim_mode
	
func _input(event):
	# press events
	
	#release events
	if event is InputEventKey and not event.pressed: 
		if event.keycode==KEY_W:
			dir_vec.y=0			
			
		if event.keycode==KEY_S:
			dir_vec.y=0						
			
		if event.keycode==KEY_A:
			dir_vec.x=0						
			
		if event.keycode==KEY_D:
			dir_vec.x=0			
	
	#key pressed events
	if event is InputEventKey and event.pressed: 
		if event.keycode==KEY_SPACE:
			FireBomb()
		
		if event.keycode==KEY_W:					
			dir_vec.y=-1			
			
		if event.keycode==KEY_S:	
			dir_vec.y=1								
				
		if event.keycode==KEY_A:
			dir_vec.x=-1			
			
		if event.keycode==KEY_D:
			dir_vec.x=1			
					
	
	# Controller actions	
	if Input.is_action_pressed("ui_left"):
		dir_vec.x=-1
	elif Input.is_action_pressed("ui_right"):
		dir_vec.x=1
	if Input.is_action_pressed("ui_up"):
		dir_vec.y=-1
	elif Input.is_action_pressed("ui_down"):
		dir_vec.y=1
	
	if Input.is_action_just_released("ui_left"):
		dir_vec.x=0
	elif Input.is_action_just_released("ui_right"):
		dir_vec.x=0
	if Input.is_action_just_released("ui_up"):
		dir_vec.y=0
	elif Input.is_action_just_released("ui_down"):
		dir_vec.y=0
	
	if Input.is_action_just_pressed("fire"):
		FireBomb()


func _physics_process(delta):
	var collider
	var tile_name:String

	# mobile devices
	if DisplayServer.is_touchscreen_available() and joystick:		
		# get joystick value and normalize it
		vec = joystick.get_value().normalized()
	else:
		# keyboard based movement
		vec = dir_vec.normalized()
		
	if !GameInstance.paused:			
			
		set_velocity(vec * 150)
		move_and_slide()		
		
		if vec!=Vector2.ZERO:
			last_vector = vec
			if not $AudioStreamPlayer2D.playing: 
				$AudioStreamPlayer2D.play()			
			$AnimationTree.set("parameters/move_vector/blend_position",vec)
			
			$AnimationTree.set("parameters/idle/blend_position",vec)
			anim_mode.travel("move_vector")
			
		else:			
			anim_mode.travel("idle")
			$AudioStreamPlayer2D.stop()		

			
	var collision = get_last_slide_collision()
	if collision:
		collider = collision.get_collider()
		if collider is TileMap:
			# Método 1: Usar directamente get_coords_for_body_rid (requiere conocer el RID)
			#var body_rid = collision.get_collider_rid()
			#var cell_coords = collider.get_coords_for_body_rid(body_rid)
			
			# Método 2: Usar conversión de posición (más universal)
			var local_pos = collider.to_local(collision.get_position())
			var cell_coords = collider.local_to_map(local_pos)
			
			# Obtener TileData (el primer parámetro es el índice de capa Layer, generalmente 0)
			var tile_data = collider.get_cell_tile_data(0, cell_coords)
			if tile_data:
				tile_name = tile_data.get_custom_data("name")
				print(tile_name)
			match tile_name:
				"door":					
					 # disable collider
					get_parent().ToggleCollision(true)
					# pause and display question
					var panel = preload("res://UI/QuestionPanel.tscn").instantiate()
					#panel.connect("correct",get_parent().get_node("../SceneInfo"),"correct")
					#panel.connect("wrong",get_parent().get_node("../SceneInfo"),"wrong")
					panel.mode = 1
					#panel.x = map_point.x
					#panel.y = map_point.y
					panel.tmap = collider
					get_parent().get_node("../CanvasLayer").add_child(panel)
				"exit":
					var exit_door = exit_anim.instantiate()
					exit_door.connect("finished", Callable(self, "_exit_anim_end"))
					get_parent().get_parent().add_child(exit_door)
					#exit_door.position =collider.map_to_local(Vector2(map_point.x, map_point.y))
		stream_player.stop()
		

			#$RayCast2D.target_position = vec* Vector2(30,30)
			#print("Collided with: ", coll.collider.name)
				
		
func _process(delta: float) -> void:
	if map_mode:
		counter+=delta
		if counter>0.5:
			counter=0
			if $Sprite2D.scale.x==1:
				$Sprite2D.scale.x=2
				$Sprite2D.scale.y=2
			else:
				$Sprite2D.scale.x=1
				$Sprite2D.scale.y=1
	else:
		if $Sprite2D.scale.x==2:
			$Sprite2D.scale.x=1
			$Sprite2D.scale.y=1

func ToggleCollision(toggle:bool):
	$CollisionShape2D.disabled = toggle


func ToggleCamera(toggle:bool):
	$Camera2D.current = toggle


func FireBomb():
	if GameInstance.bombs==0:
		return
	GameInstance.bombs-=1
	get_parent().get_node("CanvasLayer/UI").set_bombs(GameInstance.bombs)
	GameInstance.BombsUsed+=1
	var b = bomb.instantiate()	
	
	b.dir = last_vector

	get_parent().add_child(b)
	b.position = position + last_vector * 25

func mute_sound():
	$AudioStreamPlayer2D.stop()

func _petrify():	
	emit_signal("animation_finished","petrify")


func _teleport():	
	emit_signal("animation_finished","teleport")
