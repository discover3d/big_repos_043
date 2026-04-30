extends CharacterBody2D
#z index of al characters changed from 0 to 1 because of the fences ordering issue

@export var move_speed : float = 200
@export var starting_direction : Vector2 = Vector2(0, 1)

@onready var animation_tree = $AnimationTree
@onready var state_machine = animation_tree.get("parameters/playback")



func _ready() -> void:
	update_animation_parameters(starting_direction)


func _physics_process(delta: float) -> void:
	#input direction
	var input_direction = Vector2(
		# positive value - negative value
		Input.get_action_strength("right") - Input.get_action_strength("left"),
		Input.get_action_strength("down") - Input.get_action_strength("up")
	)
	
	update_animation_parameters(input_direction)
	
	#velocity
	velocity = input_direction * move_speed
	
	#move character
	move_and_slide()
	
	pick_new_state()
	
func update_animation_parameters(move_input : Vector2):
	if (move_input != Vector2.ZERO):
		animation_tree.set("parameters/Idle/blend_position", move_input)
		animation_tree.set("parameters/Walk/blend_position", move_input)
		
#choose state based on what happened to the player
func pick_new_state():
	if(velocity != Vector2.ZERO):
		state_machine.travel("Walk")
	else:
		state_machine.travel("Idle")
