extends VBoxContainer

var default_btn
var define_btn

func _ready():
	default_btn = self.get_node("NinePatchRect/Default")
	default_btn.connect("button_down", self, "on_default")
	define_btn = self.get_node("NinePatchRect/Define")
	define_btn.connect("button_down", self, "on_define")

func set_text(_text):
	self.get_node("NinePatchRect/Label").text = _text

signal _event_default
func on_default():
	emit_signal("_event_default", true)
	
func on_define():
	emit_signal("_event_default", false)


