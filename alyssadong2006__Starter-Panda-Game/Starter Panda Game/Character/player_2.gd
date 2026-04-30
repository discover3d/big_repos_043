extends CharacterBody2D
#z index of al characters changed from 0 to 1 because of the fences ordering issue

@export var move_speed : float = 200
@export var starting_direction : Vector2 = Vector2(0, 1)

@onready var animation_tree = $AnimationTree
@onready var state_machine = animation_tree.get("parameters/playback")

#edit
#signal interacted_with_npc

func _ready() -> void:
	update_animation_parameters(starting_direction)
	#$NPCs.connect("area_entered", self, "_on_npc_area_entered") #edit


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

#edit_________________________________________
"""
func _input(event):
	if event.is_action_pressed("ui_select"):
		emit_signal("interacted_with_npc")
		
func _on_interacted_with_npc(npc):
	var conversation_screen = load("ConversationScreen.tscn").instance()
	conversation_screen.connect("_on_conversation_screen_opened", self, "_on_conversation_screen_opened")
	conversation_screen.popup_centered()
	get_tree().current_scene.paused = true
	conversation_screen.emit_signal("_on_conversation_screen_opened", npc.name)

func _on_npc_area_entered(area):
	if area.name.startswith("NPC"):
		var npc = area.get_parent()
		connect("interacted_with_npc", area, "_on_player_interacted")
"""
