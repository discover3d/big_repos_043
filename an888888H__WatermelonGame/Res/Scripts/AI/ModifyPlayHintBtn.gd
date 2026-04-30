extends Button

var is_can_btn
var show_label

func init():
	if (show_label != ""):
		self.get_node("Label").text = show_label
#	if (is_can_btn):
#		# 设置主题中按钮的字体颜色#21a746  8a8a8a
#		self.get_node("Label").self_modulate = Color("21a746")
	if (is_can_btn):
		self.connect("button_down", self, "on_send_hint_info")

func on_send_hint_info():
	AI.send_message(self.get_node("Label").text)
