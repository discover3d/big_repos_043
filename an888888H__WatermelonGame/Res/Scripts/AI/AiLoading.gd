extends VBoxContainer

var timer
var wait_img

signal _event_timeout_3

func _ready():
	
	self.visible = false
	wait_img = self.get_node("PanelContainer/Message/wait")
	
	timer = get_node("Timer")
	timer.connect("timeout", self, "_on_timer_timeout")
	timer.wait_time = 1
	timer.start()

func _process(delta):
	wait_img.rect_rotation +=10

func _on_timer_timeout():
	if (timer.wait_time == 1):
		self.visible = true
		
		timer.wait_time = 3
	elif (timer.wait_time == 3):
		timer.stop()
		
		emit_signal("_event_timeout_3")
		
		self.queue_free()
		




