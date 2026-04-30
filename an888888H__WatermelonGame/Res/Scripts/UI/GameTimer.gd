extends Panel

var countdown_time
var timer
var label

func _ready():
	if (!GameSetting.game_timer_enable): return
	self.visible = true
	countdown_time = GameSetting.countdown_time
	timer = self.get_node("Timer")
	label = self.get_node("Label")
	label.text = str(countdown_time)
	timer.connect("timeout", self, "on_timer_timeout")
	timer.start()
	
func on_timer_timeout():
	if (GlobalSetting.game_is_pause()):
		timer.stop()
		return
	
	countdown_time -= 1
	
	if countdown_time == 0:
		# 倒计时结束的逻辑
		timer.stop()
		label.text = "0"
		if(GameManager.key_enable):
			GameManager.emit_signal("_event_game_over", "Lose")
		else:
			GameManager.emit_signal("_event_game_over", "You Won!")
	else:
		# 输出当前剩余时间
		if (countdown_time <=5): label.self_modulate =Color.red
		label.text = str(countdown_time)


