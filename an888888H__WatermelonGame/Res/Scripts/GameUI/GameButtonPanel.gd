extends Node

var stop_btn
var ai_btn

func _ready():
	stop_btn = self.get_node("Stop")
	stop_btn.connect("button_down", self, "on_game_stop")
	ai_btn = self.get_node("AI")
	ai_btn.connect("button_down", self, "on_open_ai")
	
	#区分创建游戏和游玩游戏
	if (GameSetting.create_game):
		create_game()
	else:
		play_game()

func on_game_stop():
	GameManager.emit_signal("_event_game_over", "Pause")
func on_open_ai():
	GameSetting.ai_panel.visible = true
	GlobalSetting.game_pause()

func create_game():
	pass
func play_game():
	ai_btn.visible = false
