extends NinePatchRect

var timer

func _ready():
	timer = self.get_node("Timer")
	timer.connect("timeout", self, "_on_timer_timeout")
	timer.wait_time = 2
	timer.start()
	
func _on_timer_timeout():
	if (timer.wait_time == 2):
		timer.stop()
		self.queue_free()
