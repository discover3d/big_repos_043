extends Node
var puzzle_levels = []
var puzzle_last_level_completed = 0;

var classic_level_hints = [
	null,
	"Use the space bar to dictate when persons use the bathroom. Be careful not to assign more than one person to a urinal!",
	"Use the arrow keys and the space bar (select) to place persons in socially appropriate spots before the timer runs out! Not too close!",
	"If there are no stalls with an empty stall in between, it is ok to squeeze in between two people :) ",
	"Sometimes people will already be in the bathroom and taking their sweet time.",
	"If there are no stalls with an empty stall in between, it is ok to squeeze in next to people :) ",
]

var classic_levels = [
	null,
	"res://scenes/classic_level_1.tscn",
	"res://scenes/classic_level_2.tscn",
	"res://scenes/classic_level_3.tscn",
	"res://scenes/classic_level_4.tscn",
	"res://scenes/classic_level_5.tscn"
]
var classic_last_level_completed = 0;

func save_to_disk():
	var config = ConfigFile.new()
	config.set_value("classic_mode_data", "classic_last_level_completed", classic_last_level_completed)
	config.set_value("puzzle_mode_data", "puzzle_last_level_completed", puzzle_last_level_completed)
	config.save("user://bathroometiquette.cfg")
	
func load_from_disk():
	var config = ConfigFile.new()
	var err = config.load("user://bathroometiquette.cfg")
	if err != OK:
		return
	classic_last_level_completed = config.get_value("classic_mode_data", "classic_last_level_completed")
	puzzle_last_level_completed = config.get_value("puzzle_mode_data", "puzzle_last_level_completed")
	

func classic_incrememnt_last_level_completed_if_applicable(level_source):
	var index_of_source = classic_levels.find(level_source)
	if index_of_source > classic_last_level_completed:
		classic_last_level_completed = index_of_source
		save_to_disk()
	return;
		
func classic_go_to_next_level():
	if classic_last_level_completed + 1 < len(classic_levels):
		get_tree().change_scene_to_file(classic_levels[classic_last_level_completed +1])

func classic_go_to_current_level():
	if classic_levels[classic_last_level_completed]:
		get_tree().change_scene_to_file(classic_levels[classic_last_level_completed])

# Called when the node enters the scene tree for the first time.
func _ready():
	load_from_disk()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

