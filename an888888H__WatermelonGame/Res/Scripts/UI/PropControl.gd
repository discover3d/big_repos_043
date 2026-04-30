extends Node

var bomb_panel
var swap_card_panel
var lightning_panel
var freeze_panel
var game_control
func _ready():
	init_count()
	game_control = self.get_parent().get_parent().get_node("Control")

	bomb_panel = self.get_node("BombPanel")
	bomb_panel.get_node("Count/Label").text = str(count_dic.get(str(PropData._prop_type.bomb)))
	var bomb_info = PropData.get_info_by_id(PropData._prop_type.bomb)
	bomb_panel.get_node("TextureButton").texture_normal = ResourceManager.load(bomb_info.get("name"), bomb_info.get("pic"))
	bomb_panel.get_node("TextureButton").connect("button_down", self, "on_add_bomb")
	
	swap_card_panel = self.get_node("SwapCardPanel")
	swap_card_panel.get_node("Count/Label").text = str(count_dic.get(str(PropData._prop_type.swap_card)))
	var swap_card_info = PropData.get_info_by_id(PropData._prop_type.swap_card)
	swap_card_panel.get_node("TextureButton").texture_normal = ResourceManager.load(swap_card_info.get("name"), swap_card_info.get("pic"))
	swap_card_panel.get_node("TextureButton").connect("button_down", self, "on_refresh_fruit")
	
	lightning_panel = self.get_node("Lightning")
	lightning_panel.get_node("Count/Label").text = str(count_dic.get(str(PropData._prop_type.lightning)))
	var lightning_info = PropData.get_info_by_id(PropData._prop_type.lightning)
	lightning_panel.get_node("TextureButton").texture_normal = ResourceManager.load(lightning_info.get("name"), lightning_info.get("pic"))
	lightning_panel.get_node("TextureButton").connect("button_down", self, "on_add_lightning")
	
	freeze_panel = self.get_node("Freeze")
	freeze_panel.get_node("Count/Label").text = str(count_dic.get(str(PropData._prop_type.freeze)))
	var freeze_info = PropData.get_info_by_id(PropData._prop_type.freeze)
	freeze_panel.get_node("TextureButton").texture_normal = ResourceManager.load(freeze_info.get("name"), freeze_info.get("pic"))
	freeze_panel.get_node("TextureButton").connect("button_down", self, "on_add_freeze")
var count_dic = {}
func init_count():
	for k in PropData.property_dic:
		count_dic[str(k.get("id"))] = k.get("count")
func add_count_by_id(_id, _count):
	var count = count_dic.get(str(_id))
	count +=_count
	count_dic[str(_id)] = count

func on_add_bomb():
	if (game_control.current_watermelon == null): return
	if(game_control.current_watermelon.name == "Bomb"): return
	add_count_by_id(PropData._prop_type.bomb, -1)
	var count = count_dic.get(str(PropData._prop_type.bomb))
	if (count <0):
		bomb_panel.get_node("Count/Label").text = "0"
		return
	bomb_panel.get_node("Count/Label").text = str(count)
	GlobalSetting.emit_signal("_event_use_prop", PropData._prop_type.bomb)
func on_refresh_fruit():
	if (game_control.current_watermelon == null): return
	if (game_control.refresh_pool.size() <=1):
		GameSetting.ai_panel.load_message_tips("Swap card can't be used when only one object can be spawned")
		return
	add_count_by_id(PropData._prop_type.swap_card, -1)
	var count = count_dic.get(str(PropData._prop_type.swap_card))
	if (count <0):
		swap_card_panel.get_node("Count/Label").text = "0"
		return
	swap_card_panel.get_node("Count/Label").text = str(count)
	GlobalSetting.emit_signal("_event_use_prop", PropData._prop_type.swap_card)
func on_add_lightning():
	if (game_control.current_watermelon == null): return
	if(game_control.current_watermelon.name == "Lightning"): return
	add_count_by_id(PropData._prop_type.lightning, -1)
	var count = count_dic.get(str(PropData._prop_type.lightning))
	if (count <0):
		lightning_panel.get_node("Count/Label").text = "0"
		return
	lightning_panel.get_node("Count/Label").text = str(count)
	GlobalSetting.emit_signal("_event_use_prop", PropData._prop_type.lightning)
func on_add_freeze():
	if (game_control.current_watermelon == null): return
	if(game_control.current_watermelon.name == "Freeze"): return
	add_count_by_id(PropData._prop_type.freeze, -1)
	var count = count_dic.get(str(PropData._prop_type.freeze))
	if (count <0):
		freeze_panel.get_node("Count/Label").text = "0"
		return
	freeze_panel.get_node("Count/Label").text = str(count)
	GlobalSetting.emit_signal("_event_use_prop", PropData._prop_type.freeze)
