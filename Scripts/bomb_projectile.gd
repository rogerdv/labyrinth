extends CharacterBody2D


@export var dir: Vector2
var BlastSound = preload("res://Sounds/8bit_bomb_explosion.wav")

func _ready() -> void:
	pass # Replace with function body.

func _physics_process(delta):
	
	set_velocity(dir*500)
	set_up_direction(Vector2(0,0))
	set_floor_stop_on_slope_enabled(true)
	move_and_slide()
	if  (get_slide_collision_count()>0):
		var collider = get_slide_collision(0)		
		#var coll = get_slide_collision(0)
		#print("Collided with: ", coll.collider.name)
		$RayCast2D.target_position = Vector2(45,45)*dir
