extends CharacterBody2D

enum PANDA_NPC_STATE { IDLE, WALK}

@export var move_speed : float = 70
@export var idle_time : float = 5 
@export var walk_time : float = 2

@onready var animation_tree = $AnimationTree
@onready var state_machine = animation_tree.get("parameters/playback")
@onready var sprite = $Sprite2D
@onready var timer = $Timer

var move_direction : Vector2 = Vector2.ZERO
var current_state : PANDA_NPC_STATE = PANDA_NPC_STATE.IDLE

func _ready():
	pick_new_state()

func _physics_process(_delta):
	
	update_animation_parameters(move_direction)
	
	if(current_state == PANDA_NPC_STATE.WALK):
		velocity = move_direction * move_speed
		move_and_slide()


func select_new_direction():
	move_direction = Vector2(
		randi_range(-1, 1),
		randi_range(-1, 1)
	)

func pick_new_state():
	if(current_state == PANDA_NPC_STATE.IDLE):
		state_machine.travel("Walk")
		current_state = PANDA_NPC_STATE.WALK
		select_new_direction()
		timer.start(walk_time)
	elif(current_state == PANDA_NPC_STATE.WALK):
		state_machine.travel("Idle")
		current_state = PANDA_NPC_STATE.IDLE
		timer.start(idle_time)

func update_animation_parameters(move : Vector2):
	if (move != Vector2.ZERO):
		animation_tree.set("parameters/Idle/blend_position", move)
		animation_tree.set("parameters/Walk/blend_position", move)

func _on_timer_timeout():
	pick_new_state()
	

