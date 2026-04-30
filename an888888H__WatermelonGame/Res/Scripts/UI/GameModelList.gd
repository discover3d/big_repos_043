extends VBoxContainer

var base_btn
var advanced_btn
var expert_btn

func _ready():
	base_btn = self.get_node("NinePatchRect3/Info/Button")
	advanced_btn = self.get_node("NinePatchRect3/Info2/Button")
	expert_btn = self.get_node("NinePatchRect3/Info3/Button")
	
	base_btn.connect("button_down", self, "on_base_button_down_callback")
	advanced_btn.connect("button_down", self, "on_advanced_button_down_callback")
	expert_btn.connect("button_down", self, "on_expert_button_down_callback")

func on_base_button_down_callback():
	GameSetting.set_game_mode(GameSetting._game_mode.basic)
	GlobalSetting.is_show_play_game_in_ai_words = true
	AI.send_message_from_ai("Base Mode has been set, Please enter the game and experience it!")
func on_advanced_button_down_callback():
	GameSetting.set_game_mode(GameSetting._game_mode.advanced)
	GlobalSetting.is_show_play_game_in_ai_words = true
	AI.send_message_from_ai("Advanced Mode has been set, Please enter the game and experience it!")
func on_expert_button_down_callback():
	GameSetting.set_game_mode(GameSetting._game_mode.expert)
	GlobalSetting.is_show_play_game_in_ai_words = true
	AI.send_message_from_ai("Expert Mode has been set, Please enter the game and experience it!")

