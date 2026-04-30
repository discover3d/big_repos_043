extends Node2D
@export_enum("paused", "win", "fail") var win_fail_pause_state : String
var old_win_fail_pause_state = "paused"

# Called when the node enters the scene tree for the first time.
func _ready():
	$ButtonContainers/BackToMainMenu.connect("pressed", return_to_main_menu)
	$ButtonContainers/ToNextLevel.connect("pressed", to_next_level)
	$ButtonContainers/Retry.connect("pressed", retry_level)
	$ButtonContainers/Resume.connect("pressed", resume_level)
	pass # Replace with function body.
	
func hide_all():
	$PausedIconography.visible = false
	$FailIconography.visible = false 
	$WinIconography.visible = false

func hide_show_iconography(change_to):
	hide_all()
	if change_to == "win":
		$WinIconography.visible = true
	elif change_to == "fail":
		$FailIconography.visible = true
	else:
		$PausedIconography.visible = true

func hide_all_buttons():
	$ButtonContainers/BackToMainMenu.visible = false
	$ButtonContainers/ToNextLevel.visible = false
	$ButtonContainers/Retry.visible = false
	$ButtonContainers/Resume.visible = false
	$ButtonContainers/LastLevelNote.visible = false

func hide_show_buttons(change_to):
	hide_all_buttons()
	if change_to == "win":
		$ButtonContainers/BackToMainMenu.visible = true
		if len(save_state.classic_levels) -1 > save_state.classic_last_level_completed:
			$ButtonContainers/ToNextLevel.visible = true
		else:
			$ButtonContainers/LastLevelNote.visible = true
	elif change_to == "fail":
		$ButtonContainers/BackToMainMenu.visible = true
		$ButtonContainers/Retry.visible = true
	else:
		$ButtonContainers/BackToMainMenu.visible = true
		$ButtonContainers/Retry.visible = true
		$ButtonContainers/Resume.visible = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if old_win_fail_pause_state != win_fail_pause_state :
		hide_show_iconography(win_fail_pause_state)
		hide_show_buttons(win_fail_pause_state)
		old_win_fail_pause_state = win_fail_pause_state
	pass
	
func return_to_main_menu():
	print("got here return to main menu")
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/title_menu.tscn")
	
func to_next_level():
	print("got here to next level")
	get_tree().paused = false
	save_state.classic_go_to_next_level()

func retry_level():
	print("got here to retry level")
	get_tree().paused = false
	get_tree().reload_current_scene()
	
func resume_level():
	print("got here to resume level")
	var state_screen_ref = get_parent().get_node("state_screen")
	state_screen_ref.visible = false
	get_tree().paused = false
