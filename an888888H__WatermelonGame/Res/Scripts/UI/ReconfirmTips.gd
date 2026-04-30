extends Panel

var confirm_btn
var cancel_btn

func _ready():
	confirm_btn = self.get_node("Confirm")
	confirm_btn.connect("button_down", self, "on_confirm")
	cancel_btn = self.get_node("Cancel")
	cancel_btn.connect("button_down", self, "on_cancel")

func set_text(_text):
	self.get_node("Label").text = _text

signal _event_reconform
func on_confirm():
	emit_signal("_event_reconform", true)
	self.queue_free()

func on_cancel():
	emit_signal("_event_reconform", false)
	self.queue_free()
