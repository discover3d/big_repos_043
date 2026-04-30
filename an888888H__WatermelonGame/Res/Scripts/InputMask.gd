extends Node

func _ready():
	if (OS.get_name() == "HTML5"):
		self.visible = true
		self.connect("button_down", self, "on_get_user_input")

func on_get_user_input():
	HtmlPluginManager.show_virtual_keyboard(self.get_parent())
#	self.get_parent().text = user_input
