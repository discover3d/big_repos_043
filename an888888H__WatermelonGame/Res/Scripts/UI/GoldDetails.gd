extends VBoxContainer

var info
func set_info(_info):
	info = _info
var gold_type
var gold_list_of_dialogue

var icon
var name_label

#可修改UI  Score Probability Size
var score_text_edit
var score_modify_button
var probability_text_edit
var probability_modify_button
var size_text_edit
var size_modify_button


var add_btn
var reduce_btn
var change_pic_btn
func init():
	gold_list_of_dialogue = preload("res://Res/Scripts/UI/GoldListOfDialogue.gd")
	name_label = self.get_node("NinePatchRect3/BirdInfo/Name")
	name_label.text = info.get("name")
	init_score_panel()
	icon = self.get_node("NinePatchRect3/BirdInfo/Icon")
	icon.texture = ResourceManager.load(info.get("name"), info.get("pic"))
	add_btn = self.get_node("NinePatchRect3/Add")
#	add_btn.connect("button_down", self, "on_add_button_down")
	reduce_btn = self.get_node("NinePatchRect3/Reduce")
#	reduce_btn.connect("button_down", self, "on_reduce_button_down")
	change_pic_btn = self.get_node("NinePatchRect3/ChangePic")
	if (!change_pic_btn.is_connected("button_down", self, "on_change_pic_button_down")):
		change_pic_btn.connect("button_down", self, "on_change_pic_button_down")

func init_score_panel():
	score_text_edit = self.get_node("NinePatchRect3/GridContainer/Score/TextEdit")
	score_text_edit.text = str(info.get("score"))
	score_modify_button = self.get_node("NinePatchRect3/GridContainer/Score/TextureButton")
	score_modify_button.connect("button_down", self, "on_score_modify_button")


	probability_text_edit = self.get_node("NinePatchRect3/GridContainer/Probability/TextEdit")
	probability_text_edit.text = str(info.get("weight"))
	probability_modify_button = self.get_node("NinePatchRect3/GridContainer/Probability/TextureButton")
	probability_modify_button.connect("button_down", self, "on_probability_modify_button")
	
	size_text_edit = self.get_node("NinePatchRect3/GridContainer/Size/TextEdit")
	size_text_edit.text = str(info.get("size") *10)
	size_modify_button = self.get_node("NinePatchRect3/GridContainer/Size/TextureButton")
	size_modify_button.connect("button_down", self, "on_size_modify_button")
	
	if (gold_type == gold_list_of_dialogue._gold_type.prop):
		self.get_node("NinePatchRect3/GridContainer/Score").visible = false
		self.get_node("NinePatchRect3/GridContainer/Size").visible = false
		if (info.id == PropData._prop_type.swap_card):
			self.get_node("NinePatchRect3/GridContainer/Probability").visible = false
			self.get_node("NinePatchRect3").rect_min_size.y = 150
		else:
			self.get_node("NinePatchRect3").rect_min_size.y = 200

func on_score_modify_button():
	var can_convert = score_text_edit.text.is_valid_integer()
	if (!can_convert):
		GameSetting.ai_panel.load_message_tips("Please enter a valid integer value!")
		return
	WatermelonData.change_watermelon_score_by_name(info.get("name"), int(score_text_edit.text))
	GameSetting.ai_panel.load_message_tips("Score set successfully")
func on_probability_modify_button():
	var can_convert = probability_text_edit.text.is_valid_integer()
	if (!can_convert):
		GameSetting.ai_panel.load_message_tips("Please enter a valid integer value!")
		return
	if (gold_type == gold_list_of_dialogue._gold_type.fruit):
		if (!WatermelonData.set_watermelon_weight_by_name(info.get("name"), int(probability_text_edit.text))):
			GameSetting.ai_panel.load_message_tips("The probability range should be between 0 and 100")
		else:
			GameSetting.ai_panel.load_message_tips("Probability set successfully")
	elif (gold_type == gold_list_of_dialogue._gold_type.prop):
		if (!PropData.set_prop_weight_by_name(info.get("name"), int(probability_text_edit.text))):
			GameSetting.ai_panel.load_message_tips("The probability range should be between 0 and 100")
		else:
			GameSetting.ai_panel.load_message_tips("Probability set successfully")
func on_size_modify_button():
	var can_convert = size_text_edit.text.is_valid_integer()
	if (!can_convert):
		GameSetting.ai_panel.load_message_tips("Please enter a valid integer value!")
		return
	if (!WatermelonData.set_watermelon_size_by_name(info.get("name"), int(size_text_edit.text) *0.1)):
		GameSetting.ai_panel.load_message_tips("The size range should be between 1 and 20 ")
	else:
		GameSetting.ai_panel.load_message_tips("Size set successfully")


var tips = null
func load_tips():
	tips = load("res://Res/Prefabs/UI/MessageTipsNoMask.tscn").instance()
	GameSetting.ai_panel.add_child(tips)
func set_tips(_message = "Successfully modified！"):
	if (tips == null || !is_instance_valid(tips)):
		load_tips()
	tips.modify_label(_message)
	tips.init()
	
func on_change_pic_button_down():
	var select_pic_panel
	AiHelper.connect("_event_texture_dispose_by_type", self, "on_texture_dispose")
	AiHelper.open_phone_album(AI._change_type.object, info.get("name"))  #先根据名字当资源的唯一标识

func on_texture_dispose(_type, _texture):
	AiHelper.disconnect("_event_texture_dispose_by_type", self, "on_texture_dispose")
	if (_type == AI._change_type.object):
		set_pic(_texture)

func set_pic(_texture):
	var texture_info = FileUtility.serialized_texture(_texture)
	info["pic"] = texture_info
	if (gold_type == gold_list_of_dialogue._gold_type.fruit):
		WatermelonData.save_data()
	elif (gold_type == gold_list_of_dialogue._gold_type.prop):
		PropData.save_data()
	icon.texture = _texture
	set_tips()

var current_focus_obj = null
var is_pop_keybord = false
var is_pop_keybord_already = false
func _process(delta):
	if (score_text_edit.has_focus()):
		current_focus_obj = score_text_edit
		ui_upspring()
	elif (probability_text_edit.has_focus()):
		current_focus_obj = probability_text_edit
		ui_upspring()
	elif (size_text_edit.has_focus()):
		current_focus_obj = size_text_edit
		ui_upspring()
	else:
		ui_landing()
	if (is_pop_keybord_already):
		if (OS.get_virtual_keyboard_height() >0): return
		is_pop_keybord_already = false
		is_pop_keybord = false
		ui_landing()
		
func ui_upspring():
	if (is_pop_keybord): return
	print(self.rect_global_position)
	if (self.rect_global_position.y <1200): return
	if (OS.get_virtual_keyboard_height() <=0): return
	is_pop_keybord = true
	is_pop_keybord_already = true
	GameSetting.ai_panel.get_parent().rect_position.y = -OS.get_virtual_keyboard_height()

func ui_landing():
	if (current_focus_obj == null): return
	current_focus_obj.release_focus()
	current_focus_obj = null
	if (SceneManager.current_game_state == SceneManager._current_game_state.game):
		GameSetting.ai_panel.get_parent().rect_position.y = GameSetting.ai_panel.talk_window_pos_record.y
	else:
		GameSetting.ai_panel.get_parent().rect_position.y = 0








