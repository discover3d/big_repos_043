extends Node

func _init():
	GameSetting.game_ui2 = self

var tips_path
func _ready():
	if (GameSetting.create_game):
		create_game()
	else:
		play_game()

var tips = null
func _on_open_game_over_ui(_text):
	GlobalSetting.game_pause()

	if (tips != null && is_instance_valid(tips)): return
	tips = load(tips_path).instance()
	if (_text == "Lose"):
		tips.set_game_state(tips._game_state.lose)
	elif (_text == "You Won!"):
		tips.set_game_state(tips._game_state.win)
	else:
		tips.set_game_state(tips._game_state.pause)
	self.add_child(tips)

func on_open_game_over_ui_edit(_text):
	GlobalSetting.game_pause()
	if (tips != null && is_instance_valid(tips)): return
	tips = load(tips_path).instance()
	self.add_child(tips)
	tips.set_game_label(_text)

func create_game():
	tips_path = "res://Res/Prefabs/UI/Tip.tscn"
	GameManager.connect("_event_game_over", self , "on_open_game_over_ui_edit")
func play_game():
	tips_path = "res://Res/Prefabs/UI/AppTip.tscn"
	GameManager.connect("_event_game_over", self , "_on_open_game_over_ui")
