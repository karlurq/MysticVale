extends CharacterBody2D

@export var npc_name: String = "Villager"
@export_multiline var dialogue_text: String = "Hey there, I'm patrolling around."
@export var sprite_frames: SpriteFrames
@export var speed: float = 40.0
@export var move_distance: float = 64.0  
@export var idle_time: float = 1.5      

var direction := 1
var start_position: Vector2
var player_in_range := false
var moving := true



func _ready():
	if sprite_frames:
		$AnimatedSprite2D.frames = sprite_frames
		
		$AnimatedSprite2D.play("man_idle") 
	
	start_position = global_position
	$Area2D.body_entered.connect(_on_body_entered)
	$Area2D.body_exited.connect(_on_body_exited)
	
	
	move_npc()



func move_npc():
	
	while true:
		# CRITICAL FIX: Add a check to ensure the node is still in the scene tree 
		
		if not is_inside_tree():
			return 

		if moving:
			
			velocity.x = direction * speed
			move_and_slide()
			
			
			$AnimatedSprite2D.flip_h = direction < 0
			
			
			if abs(global_position.x - start_position.x) >= move_distance:
				direction *= -1
				moving = false
				$AnimatedSprite2D.play("man_idle")
				
				
				if is_inside_tree():
					await get_tree().create_timer(idle_time).timeout
				
				moving = true
				$AnimatedSprite2D.play("man_walk")
		
		# CRITICAL FIX: Use is_inside_tree() before the final await to prevent the null instance crash
		if is_inside_tree():
			await get_tree().process_frame
		else:
			return 
		

func _process(_delta):
	if player_in_range and Input.is_action_just_pressed("ui_accept"):
		talk()

func _on_body_entered(body):
	if body.is_in_group("character"): 
		player_in_range = true
		print(npc_name + " is nearby.")

func _on_body_exited(body):
	if body.is_in_group("character"):
		player_in_range = false
		print(npc_name + " is far away.")

func talk():
	print(npc_name + ": " + dialogue_text)
