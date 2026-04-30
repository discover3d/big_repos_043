extends Panel

var btn
var info
var gold_list_obj

func _ready():
	btn = self.get_node("Button")
	btn.connect("button_down", self, "on_btn_down")
	
func on_btn_down():
	var details = load("res://Res/Prefabs/UI/GoldDetails.tscn").instance()
	details.set_info(info)
	details.gold_type = gold_list_obj.gold_type
	details.init()
	GameSetting.ai_panel._add_talk_content(details)
