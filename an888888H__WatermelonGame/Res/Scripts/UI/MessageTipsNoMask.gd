extends Panel

func modify_label(_message):
	self.get_node("NinePatchRect/Label").text = _message

func init():
	timer =0

var timer = 0
var time = 2
func _process(delta):
	timer +=delta
	if (timer >= time):
		self.queue_free()
