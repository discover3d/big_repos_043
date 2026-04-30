extends Node2D

var player_basic : PackedScene = preload("res://scenes/player_basic.tscn")

var score = 0;
var urinalsXYStart = [350,200]
var urinalsXYEnd = [600, 200]

var animation_in_progress = false;
var selection_in_progress = false;
var current_selection = 0;
var t = 0.0;
var off_screen = Vector2(1024, 500)

var queued_person = null
var feedback_timer_holder = null

var user_queue=[{
	"name": "player_basic_01",
	"time_to_pee": 3
},
{
	"name": "player_basic_02",
	"time_to_pee": 3
},
{
	"name": "player_basic_03",
	"time_to_pee": 3
},
]

var urinals = [{
	"occupied": false,
	"animation_in_progress": false,
	"instant_fail": false,
	"x_position": 350,
	"y_position": 500,
	"position_vector": Vector2(350,500),
	"person_holder": null
},
{
	"occupied": false,
	"animation_in_progress": false,
	"instant_fail": false,
	"x_position": 480,
	"y_position": 500,
	"position_vector": Vector2(480,500),
	"person_holder": null
},
{
	"occupied": false,
	"animation_in_progress": false,
	"instant_fail": false,
	"x_position": 620,
	"y_position": 500,
	"position_vector": Vector2(620,500),
	"person_holder": null
}]

# Called when the node enters the scene tree for the first time.
func _ready():
	$GoodSelection.visible = false
	$BadSelection.visible = false
	$state_screen.visible = false
	# assign locations and place arrow: 
	$arrow_selection.position.x = urinalsXYStart[0]
	$arrow_selection.position.y = urinalsXYStart[1]
	spawn_player_basic()
	pass # Replace with function body.


func redraw_arrow():
	$arrow_selection.position.x = urinals[current_selection].x_position
	get_node("arrow_selection/FlashingArrow").play()
	get_node("arrow_selection/FlashingLight").play()

func remove_instance_closure(instance):
	return func remove_instance():
		if(instance):
			score = global_scoring.add_points_on_person_completion(score,instance)
			instance.queue_free()

	
	
func at_stall_logic():
	queued_person = null
	selection_in_progress = false;
	if len(user_queue):
		spawn_player_basic()

func animate_stand():
	queued_person.get_node("ArmAnimation").stop()
	queued_person.get_node("ArmSprite").visible  = false
	queued_person.get_node("PlayerAnimationSprite").stop()
	queued_person.get_node("PlayerAnimationSprite").play("back")
	queued_person.get_node("Timer").start()
	at_stall_logic()

func animate_walk():
	queued_person.get_node("PlayerAnimationSprite").play("walk")
	queued_person.get_node("ArmAnimation").play("arm_go_woo")
	var tween = get_tree().create_tween()
	tween.tween_property(queued_person, "position", urinals[current_selection].position_vector, 1)
	tween.tween_callback(animate_stand)

func animate_walk_off_screen(instance, index):
	instance.get_node("PlayerAnimationSprite").flip_h = -1
	instance.get_node("PlayerAnimationSprite").play("walk")
	instance.get_node("ArmSprite").flip_h = -1
	instance.get_node("ArmSprite").visible = true
	instance.get_node("ArmAnimation").play("arm_go_woo")
	var tween = get_tree().create_tween()
	tween.tween_property(instance, "position", off_screen, 2)
	tween.connect("finished", remove_instance_closure(instance))
	urinals[index].occupied = false
	urinals[index].person_holder=null
	

func on_arrow_left():
	if current_selection <0 :
		current_selection = len(urinals) - 1
	else: 
		current_selection = current_selection - 1
		
func on_arrow_right():
	if current_selection>= len(urinals) -1:
		current_selection = 0
	else:
		current_selection = current_selection + 1

func on_take_action():
	print("selecting: ", current_selection)
	# play annimation of person walking towards urinal
	t = 0.0
	selection_in_progress = true;
	urinals[current_selection].person_holder = queued_person
	urinals[current_selection].occupied = true
	animate_walk()
	# v2 when player at urinal start timer
	# when player at urinal queue next player

	
func spawn_player_basic():
	if len(user_queue):
		var next_user = user_queue.pop_at(0)
		# written as an if else for possible expansion when more player types created
		if  "player_basic" in next_user.name:
			queued_person = player_basic.instantiate()
		else:
			queued_person = player_basic.instantiate()
		queued_person.set_name(next_user.name)
		queued_person.position.x = 900
		queued_person.position.y = 500
		queued_person.get_node("PlayerAnimationSprite").play("default")
		queued_person.get_node("Timer").connect("timeout", handle_instance_timer_end(queued_person))
		add_child(queued_person)

func handle_instance_timer_end(instance):
	var name_to_hold = instance.get_name()
	return func garbage_collect_instance():
		var index = -1
		for i in range(0,len(urinals)):
			if(urinals[i].person_holder and urinals[i].person_holder.get_name() == name_to_hold):
				index = i;
		animate_walk_off_screen(instance, index)
		
func hideSelections():
	$GoodSelection.visible = false
	$BadSelection.visible = false
	if feedback_timer_holder:
		feedback_timer_holder.queue_free()
	
func create_temp_feedback_timer():
	var feedback_timer = Timer.new()
	feedback_timer.wait_time = 0.5
	feedback_timer.connect("timeout", hideSelections)
	add_child(feedback_timer)
	feedback_timer.start()
	feedback_timer_holder = feedback_timer;

func animate_good_selection():
	$GoodSelection.visible = true
	create_temp_feedback_timer()

func animate_bad_selection():
	$BadSelection.visible = true
	create_temp_feedback_timer()
		
func pauseGame():
	get_tree().paused = true
	$state_screen.win_fail_pause_state = "paused"
	$state_screen.visible = true

func winGame():
	$GoodSelection.visible = false
	$BadSelection.visible = false
	save_state.classic_incrememnt_last_level_completed_if_applicable("res://scenes/classic_level_3.tscn")
	get_tree().paused = true
	$state_screen.win_fail_pause_state = "win"
	$state_screen.visible = true

func failGame():
	$GoodSelection.visible = false
	$BadSelection.visible = false
	get_tree().paused = true
	$state_screen.win_fail_pause_state = "fail"
	$state_screen.visible = true

func is_fail_condition_reached():
	return $LevelTimeTimer.time_left<=0

func is_win_condition_reached():
	return score>=9

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if Input.is_action_just_pressed("launch_in_game_menu"):
		pauseGame()
	if Input.is_action_just_pressed("arrow_left"):
		on_arrow_left()
	if Input.is_action_just_pressed("arrow_right"):
		on_arrow_right()
	if Input.is_action_just_pressed("take_action"):
		if !selection_in_progress && (len(user_queue) || queued_person):
			if global_scoring.detect_violation(urinals,current_selection):
				animate_bad_selection()
				score = global_scoring.remove_points_on_person_violation(score,queued_person)
			else:
				animate_good_selection()
				on_take_action()

	redraw_arrow()
	$PersonsRemaining.text = "Persons Remaining: " + str((len(user_queue)))
	$Score.text = "Score: " + str(score) 
	if ! $LevelTimeTimer.is_stopped():
		$TimeRemaining.text = "Time Remaining: " + str(global_scoring.round_to_dec($LevelTimeTimer.time_left, 2))
	
	if is_win_condition_reached():
		winGame()
		
	if is_fail_condition_reached():
		failGame()

	pass
