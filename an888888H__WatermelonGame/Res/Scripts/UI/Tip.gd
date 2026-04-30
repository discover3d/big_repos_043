extends Node

var changebtn
var playbtn
var dialoguebtn
var sharebtn
var label

func _ready():
	changebtn = self.get_node("bg/Change")
	playbtn = self.get_node("bg/Play")
	dialoguebtn = self.get_node("bg/Dialogue")
	sharebtn = self.get_node("bg/Share")
	label = self.get_node("bg/Label")
	
	changebtn.connect("button_down", self, "on_quit_game")
	playbtn.connect("button_down", self, "_on_play_game")
	dialoguebtn.connect("button_down", self, "_on_open_dialogue")
	sharebtn.connect("button_down", self, "on_open_sharebtn")
	
func _on_change_game():
	GlobalSetting.is_close = true
	SceneManager.scene_skip("res://Scenes/Main.tscn", SceneManager._current_game_state.ui)

func on_quit_game():
	HtmlPluginManager.quit_game()

func _on_open_dialogue():
	GameSetting.ai_panel.visible = true
	self.queue_free()

func _on_play_game():
	yield(get_tree().create_timer(0.1), "timeout")

	if (self.get_node("bg/Lose").visible == true ||
		self.get_node("bg/Win").visible == true):
		SceneManager.scene_skip("res://Scenes/GameScene.tscn", SceneManager._current_game_state.game)

	if (GlobalSetting.is_edtior_game):
		GlobalSetting.is_edtior_game = false
		SceneManager.scene_skip("res://Scenes/GameScene.tscn", SceneManager._current_game_state.game)
	else:
		GlobalSetting.game_start()
		self.queue_free()

func on_open_sharebtn():
	GameSetting.ai_panel.on_share_file()
	self.queue_free()

func set_game_label(_text):
	var label = self.get_node("bg/Label")
	label.text = _text
	if (_text == "Lose"):
		label.visible = false
		self.get_node("bg").self_modulate.a = 0
		self.get_node("bg/Lose").visible = true
	elif (_text == "You Won!"):
		label.visible = false
		self.get_node("bg").self_modulate.a = 0
		self.get_node("bg/Win").visible = true

func _check_game_status():
	var target = self.get_parent().get_node("Target")
	print(target.get_pig_count())
	if (target.get_pig_count() >0):
		label.text = "LOSE"
	else:
		label.text = "WIN"

 
