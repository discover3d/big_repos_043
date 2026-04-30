#在ai指令中一些需要加载ai的地方放到这里， 减少aipanel里面的代码
extends Node

var help_count =0
func open_help_panel():
	help_count +=1
	var modify_play = load("res://Res/Prefabs/AI/ModifyPlay.tscn").instance()
	if (help_count > 1):
		modify_play.is_refresh_help_text = true
	modify_play.get_node("NinePatchRect3").visible = false
	modify_play.get_node("Hint").visible = true
	GameSetting.ai_panel._add_talk_content(modify_play)

var change_type = AI._change_type.bg
var message = ""
func open_phone_album(_type, _message = ""):  #_message 用来做资源管理的key
	change_type = _type
	message = _message
	if (!FileUtility.is_connected("_event_texture_custom_over", self, "on_texture_custom_over")):
		FileUtility.connect("_event_texture_custom_over", self, "on_texture_custom_over")
	if (GameSetting.current_platform == "Windows"):
		pass
	elif(GameSetting.current_platform == "Android"):
		PluginManager.open_gallery()
	elif (GameSetting.current_platform == "iOS"):
		PluginManager.open_gallery_ios()
	elif (GameSetting.current_platform == "HTML5"):
		HtmlPluginManager.open_ablum()
#加载图片后的回调
func on_texture_custom_over(_texture, _message):  #_message 加载反馈
	if(_texture == null):
		GameSetting.ai_panel.load_message_tips(_message)
		return
	texture_load_over_dispose(_texture)
signal _event_texture_dispose_by_type
func texture_load_over_dispose(_texture):
	ResourceManager.save(_texture, message)
	if (change_type == AI._change_type.bg):
		change_bg(_texture)
	elif (change_type == AI._change_type.object):
		pass
	emit_signal("_event_texture_dispose_by_type", change_type, _texture)

func change_bg(_texture):
	var input_img = load("res://Res/Prefabs/AI/InputImg.tscn").instance()
	input_img.get_node("NinePatchRect/SelectedImg").texture = _texture
	GameSetting.ai_panel._add_talk_content(input_img)
	GameSetting.ai_panel.game_of_searching()
	GameSetting.set_bg(_texture)

func open_file_manager():
	if (!FileUtility.is_connected("_event_audio_load_over", self, "on_audio_load_over")):
		FileUtility.connect("_event_audio_load_over", self, "on_audio_load_over")
	if (GameSetting.current_platform == "Windows"):
		pass
	elif(GameSetting.current_platform == "Android"):
		PluginManager.open_file_manager()
	elif (GameSetting.current_platform == "iOS"):
		PluginManager.open_file_manager_ios()
	elif (GameSetting.current_platform == "HTML5"):
		HtmlPluginManager.load_music_file()
func on_audio_load_over(_audio_stream, _music_type, _message):
	if(_audio_stream == null):
		GameSetting.ai_panel.load_message_tips(_message)
		return
	call_deferred("change_bg_music", _audio_stream, _music_type)
func change_bg_music(_audio_stream, _music_type):
	var input_img = load("res://Res/Prefabs/AI/InputImg.tscn").instance()
	input_img.get_node("NinePatchRect/SelectedImg").texture = ResourceManager.load("audio_icon", "res://Res/Music/pic.png")
	GameSetting.ai_panel._add_talk_content(input_img)
	GameSetting.ai_panel.game_of_searching(false)
	ResourceManager.save(_audio_stream, "bg_music")
	GameSetting.set_bg_music(FileUtility.serialized_audio(_audio_stream.data))
	GameSetting.set_bg_music_type(_music_type)


func load_edit_confirm_tips():
	var game_edit_panel = load("res://Res/Prefabs/AI/GameEdit.tscn").instance()
	GameSetting.ai_panel._add_talk_content(game_edit_panel)
	return game_edit_panel

func open_fruit_list():
	var gold_list = load("res://Res/Prefabs/UI/GoldList.tscn").instance()
	gold_list.gold_type = gold_list._gold_type.fruit
	GameSetting.ai_panel._add_talk_content(gold_list)
func open_prop_list():
	var gold_list = load("res://Res/Prefabs/UI/GoldList.tscn").instance()
	gold_list.gold_type = gold_list._gold_type.prop
	GameSetting.ai_panel._add_talk_content(gold_list)
func open_compound_list():
	var compound_panel = load("res://Res/Prefabs/UI/CompoundPanel.tscn").instance()
	GameSetting.ai_panel._add_talk_content(compound_panel)
func open_mode_list():
	var game_mode_list = load("res://Res/Prefabs/AI/GameModelList.tscn").instance()
	GameSetting.ai_panel._add_talk_content(game_mode_list)
func open_weight_list():
	var weight_list = load("res://Res/Prefabs/UI/WeightList.tscn").instance()
	weight_list.gold_type = weight_list._gold_type.all
	GameSetting.ai_panel._add_talk_content(weight_list)

func open_target_score_panel():
	var target_score_panel = load("res://Res/Prefabs/UI/TargetScorePanel.tscn").instance()
	GameSetting.ai_panel.add_child(target_score_panel)
func open_score_panel_by_fruit(_fruit):
	var gold_list_of_dialogue = preload("res://Res/Scripts/UI/GoldListOfDialogue.gd")
	var info = WatermelonData.get_info_by_name(_fruit)
	if (info == null):
		GameSetting.ai_panel._generate_ai_message("Object {0} does not exist.".format([str(_fruit)]))
		return
	var score_panel = load("res://Res/Prefabs/UI/GoldDetails.tscn").instance()
	score_panel.set_info(info)
	score_panel.gold_type = gold_list_of_dialogue._gold_type.fruit
	score_panel.init()
	GameSetting.ai_panel._add_talk_content(score_panel)
func open_score_panel_by_prop(_prop):
	var gold_list_of_dialogue = preload("res://Res/Scripts/UI/GoldListOfDialogue.gd")
	var info = PropData.get_info_by_name(_prop)
	var score_panel = load("res://Res/Prefabs/UI/GoldDetails.tscn").instance()
	score_panel.set_info(info)
	score_panel.gold_type = gold_list_of_dialogue._gold_type.prop
	score_panel.init()
	GameSetting.ai_panel._add_talk_content(score_panel)




