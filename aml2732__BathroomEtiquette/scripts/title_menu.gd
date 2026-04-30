extends Control


# Called when the node enters the scene tree for the first time.
func _ready():
	$ClassicCurrentLevel.text = "Classic Current Level : " + str(save_state.classic_last_level_completed)
	$ButtonContainer/ContinueClassicMode.connect("pressed", continue_classic_mode_clicked)
	$ButtonContainer/Instructions.connect("pressed", instructions_clicked)
	$ButtonContainer/NewClassicMode.connect("pressed", new_classic_mode_clicked)
	
	if save_state.classic_last_level_completed == 0:
		$ButtonContainer/ContinueClassicMode.visible = false
		
	if save_state.puzzle_last_level_completed == 0:
		$ButtonContainer/ContinuePuzzleMode.visible = false
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func continue_classic_mode_clicked():
	if save_state.classic_last_level_completed > 0:
		save_state.classic_go_to_next_level()
	else:
		get_tree().change_scene_to_file("res://scenes/classic_level_1.tscn")

func new_classic_mode_clicked():
	save_state.classic_last_level_completed = 0 
	continue_classic_mode_clicked()

func instructions_clicked():
	get_tree().change_scene_to_file("res://scenes/instructions.tscn")
