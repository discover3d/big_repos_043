extends Node

var button
var text_edit
func _ready():
	button = self.get_node("bg/Button")
	button.connect("button_down", self, "on_button")
	text_edit = self.get_node("bg/TextEdit")

func on_button():
	var can_convert = text_edit.text.is_valid_integer()
	if (!can_convert): 
		GameSetting.ai_panel.load_message_tips("Please enter a valid integer value!")
		return
	GameSetting.set_winning_score(int(text_edit.text))
	GameSetting.ai_panel.load_message_tips("The target score is set successfully")
	self.queue_free()

