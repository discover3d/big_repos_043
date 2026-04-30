extends Node

var timer_label
var timer = 30
func _ready():
	timer_label = self.get_node("TextureRect/Label")
	timer = GameSetting.countdown_time
	if (!GameSetting.game_timer_enable):
		self.visible = false

func _process(delta):
	if (!GameSetting.game_timer_enable): return
	if (GlobalSetting.game_is_pause()): return
	timer -=delta
	if (timer <=0):
		timer =0
		GameManager.emit_signal("_event_game_over", "Lose")
	timer_label.text = str(int(timer))

