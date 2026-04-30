extends Node

var timer

func _ready():
	timer = self.get_node("NinePatchRect/Timer")
	timer.connect("timeout", self, "_on_timer_timeout")
	timer.wait_time = 2
	timer.start()

func modify_label(_message):
	self.get_node("NinePatchRect/Label").text = _message
	
func _on_timer_timeout():
	if (timer.wait_time == 2):
		timer.stop()
		self.queue_free()
