extends VBoxContainer

var example_b1
var example_b2
var example_b3
var example_b4
var ai_panel

func _ready():
	example_b1 = self.get_node("NinePatchRect3/bg4/b1")
	example_b1.connect("button_down", self, "_on_selected_game_no")
	example_b2 = self.get_node("NinePatchRect3/bg4/b2")
	example_b2.connect("button_down", self, "_on_selected_game_no")
	example_b3 = self.get_node("NinePatchRect3/bg4/b3")
	example_b3.connect("button_down", self, "_on_selected_game")
	example_b4 = self.get_node("NinePatchRect3/bg4/b4")
	example_b4.connect("button_down", self, "_on_selected_game_no")
	
	ai_panel = self.get_tree().get_root().get_node("Control/Panel/AIPanel")

func _on_selected_game_no():
	var tips = load("res://Res/Prefabs/UI/MessageTips.tscn").instance()
	ai_panel.add_child(tips)
	tips.modify_label("The game is still in production!")

var is_can_generate_game = true
func _on_selected_game():
	if (!is_can_generate_game): return
	is_can_generate_game = false
	var my_words = load("res://Res/Prefabs/AI/MyWords.tscn").instance()
	my_words.get_node("PanelContainer/Message").text = "Watermelon Game"
	funcref(ai_panel, "_add_talk_content").call_func(my_words)

	var ai_loading = load("res://Res/Prefabs/AI/AiLoading.tscn").instance()
	ai_loading.connect("_event_timeout_3", self, "_on_ai_loading_timeout_3")
	ai_loading.get_node("PanelContainer/Message").text = "Generating game"
	funcref(ai_panel, "_add_talk_content").call_func(ai_loading)
	
func _on_ai_loading_timeout_3():
	is_can_generate_game = true
	GlobalSetting.set_select_game_flag(true)
	var game_example = load("res://Res/Prefabs/AI/GamePlay.tscn").instance()
	funcref(ai_panel, "_add_talk_content").call_func(game_example)
	
	
	

