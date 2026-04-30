extends Node

var play_btn
var text_edit

func _ready():
	return
	if (TableManager.is_popup_full_name_panel()):
		pass
	elif (TableManager.get_full_name() != "" and TableManager.get_full_name() != null):
		self.visible = false
		return

	self.visible = true
	play_btn = self.get_node("Play")
	play_btn.connect("button_down", self, "on_play_game")
	text_edit = self.get_node("TextEdit")

func on_play_game():
	if (text_edit.text == ""):
		GameSetting.ai_panel.load_message_tips("Full name cannot be empty")
		return
	TableManager.set_full_name(text_edit.text)
	self.visible = false
