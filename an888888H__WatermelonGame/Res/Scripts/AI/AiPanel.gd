extends Panel

var select_pic_panel

var talk_content

var message_input
var message_sendbtn

var scroll_container

var playbtn

var quitbtn

signal _event_my_send_message

var select_pic_panel2_btn

var message_on_send = ""

#重置所有数据
var reset_btn

#记录开始的TalkWindow位置
var talk_window_pos_record 
#文件分享
var share_btn
var import_btn

func _init():
	GameSetting.ai_panel = self

func _ready():
	quitbtn = self.get_node("bg/Head/Quit/Button")
	quitbtn.connect("button_down", self, "_on_quit_game")
	
	select_pic_panel = get_parent().get_node("SelectPicPanel")
	scroll_container = self.get_node("ScrollContainer")
	talk_content = self.get_node("ScrollContainer/VBoxContainer")
	message_input = self.get_node("InputPanel/Message/Input")
	
	message_sendbtn = self.get_node("InputPanel/Send/Button")
	message_sendbtn.connect("button_down", self, "_on_send_message")
	
	self.connect("_event_my_send_message", self, "_on_send_message_last")
	
	NetworkUtility.connect("_event_request_response", self, "on_request_response")
	NetworkUtility.connect("_event_dialogue_response", self, "_on_ai_message_receive")
	
#	select_pic_panel2_btn = self.get_node("bg/Head/TextureRect/Button")
#	select_pic_panel2_btn.connect("button_down", self, "open_select_pic_panel2")
	
	AI.connect("_event_send_message", self, "_on_send_message_listen")
	AI.connect("_event_send_message_from_ai", self, "_on_send_message_from_ai_listen")

	if (SceneManager.current_game_state == SceneManager._current_game_state.ui):
		ui_dispose()
	elif (SceneManager.current_game_state == SceneManager._current_game_state.game):
		game_dispose()
	
	#网络请求回调
	NetworkUtility.connect("_event_download_response", self, "on_download_response")
	NetworkUtility.connect("_event_upload_response", self, "on_upload_response")

func ui_dispose():
	_first_enter()
	_last_enter()
	GameManager.connect("_event_overloaded_data", self, "on_overloaded_data")
	playbtn = self.get_node("bg/Head/Play")
	playbtn.connect("button_down", self, "_on_enter_game")
	share_btn = self.get_node("bg/Head/Share")
	share_btn.connect("button_down", self, "on_share_file")
	import_btn = self.get_node("bg/Head/Import")
	import_btn.connect("button_down", self, "on_import_file")

var mess_tips
func load_message_tips(_message):
	if (mess_tips == null || !is_instance_valid(mess_tips)):
		mess_tips = load("res://Res/Prefabs/UI/MessageTipsNoMask.tscn").instance()
		if (SceneManager.current_game_state == SceneManager._current_game_state.ui):
			self.get_parent().add_child(mess_tips)
		elif (SceneManager.current_game_state == SceneManager._current_game_state.game):
			self.get_parent().get_parent().add_child(mess_tips)
	mess_tips.modify_label(_message)
	mess_tips.init()

func game_dispose():
	talk_window_pos_record = self.get_parent().rect_position
	share_btn = self.get_node("bg/Head/Share")
	share_btn.connect("button_down", self, "on_share_file")
	import_btn = self.get_node("bg/Head/Import")
	import_btn.connect("button_down", self, "on_import_file")

func on_overloaded_data():
	GlobalSetting.is_select_game = true
	playbtn.visible = true
	
func _on_enter_game():
	SceneManager.scene_skip("res://Scenes/GameScene.tscn", SceneManager._current_game_state.game)

var cloud_tips
func on_share_file():
	GameManager.save_sharing_data()
	if (cloud_tips == null ||!is_instance_valid(cloud_tips)):
		cloud_tips = load("res://Res/Prefabs/UI/CloudTips.tscn").instance()
		if (SceneManager.current_game_state == SceneManager._current_game_state.ui):
			self.get_parent().add_child(cloud_tips)
		elif (SceneManager.current_game_state == SceneManager._current_game_state.game):
			self.get_parent().get_parent().add_child(cloud_tips)
	cloud_tips.open_wait()
func on_import_file():
	if(cloud_tips == null ||!is_instance_valid(cloud_tips)):
		cloud_tips = load("res://Res/Prefabs/UI/CloudTips.tscn").instance()
		self.get_parent().add_child(cloud_tips)
	cloud_tips.open(cloud_tips._open_type.download)

func open_select_pic_panel2():
	self.get_parent().get_node("SelectPicPanel2").visible = true

var is_refresh_scroll
var time = 0
var timer = 0.1

var is_pop_keybord = false
var is_pop_keybord_already = false
signal _event_has_focus
var current_focus_obj = null

#暂时作假处理
var is_delay_load_ai_message = false
var load_ai_message = ""
var delta_timer = 0
func _process(delta):
	if (is_refresh_scroll):
		time += delta
		if (time >= timer):
			is_refresh_scroll = false
			time = 0
			scroll_to_bottom()
				
	if (is_pop_keybord_already):
		if (OS.get_virtual_keyboard_height() >0): return
		is_pop_keybord_already = false
		is_pop_keybord = false
		message_input_release_focus()

	if (message_input.has_focus()):
		current_focus_obj = message_input
		message_input_has_focus()

	if (is_delay_load_ai_message):
		delta_timer += delta
		if (delta_timer >=2):
			delta_timer = 0
			is_delay_load_ai_message = false
			AI.send_message_from_ai(load_ai_message)

func _input(event):
	if event is InputEventKey:
		if (!message_input.has_focus()): return
		if event.pressed and event.scancode == KEY_ENTER:
			var text = message_input.get_text()
			text = text.lstrip("\n") #删除左侧的换行符
			message_input.set_text(text)
			_on_send_message()

func message_input_has_focus():
	if (current_focus_obj != message_input): return
	if (Input.is_key_pressed(KEY_ENTER) or Input.is_key_pressed(KEY_KP_ENTER)):
		var text = message_input.get_text()
		text = text.rstrip("\n")  #删除右侧的换行符
		message_input.set_text(text)
		_on_send_message()
	if (is_pop_keybord): return
	if (OS.get_virtual_keyboard_height() <=0): return
	is_pop_keybord = true
	is_pop_keybord_already = true
	self.get_parent().rect_position.y = -OS.get_virtual_keyboard_height()
func message_input_release_focus():
	if (current_focus_obj != message_input): return
	message_input.release_focus()
	if (SceneManager.current_game_state == SceneManager._current_game_state.game):
		self.get_parent().rect_position.y = talk_window_pos_record.y
	else:
		self.get_parent().rect_position.y = 0
func _first_enter():
	if (GlobalSetting.is_first_enter):
		GlobalSetting.is_first_enter = false
#		select_pic(AI._change_type.default)
		playbtn = self.get_node("bg/Head/Play")
#		playbtn.visible = GlobalSetting.is_select_game
func select_pic(_select_type, _is_modify_obj_pic = false):
	var img_func = load("res://Res/Prefabs/AI/ImgFunc.tscn").instance()
	img_func.select_type = _select_type
	img_func.is_modify_obj_pic = _is_modify_obj_pic
	_add_talk_content(img_func)
	
	img_func.refresh(_select_type)
	
func _last_enter():
	if (!GlobalSetting.is_close): return
	
	GlobalSetting.is_close = false
	#if (!GlobalSetting.game_pass == 1):
	var modify_play = load("res://Res/Prefabs/AI/ModifyPlay.tscn").instance()
	_add_talk_content(modify_play)

func _add_talk_content(_content):
	talk_content.add_child(_content)
	is_refresh_scroll = true

func scroll_to_bottom():
	scroll_container.scroll_vertical = talk_content.rect_size.y -scroll_container.rect_size.y

func _on_send_message():
	if (!NetworkUtility.request_again_is_can()): return
	
	message_on_send = message_input.text
	if (message_on_send == ""): return
	
	var my_words = load("res://Res/Prefabs/AI/MyWords.tscn").instance()
	var message_lab = my_words.get_node("PanelContainer/Message")
	message_lab.text = message_on_send
	if (len(message_on_send) >40):
		message_lab.autowrap = true
		message_lab.rect_min_size.x = 950
		
	_add_talk_content(my_words)
	message_input.text = ""
	NetworkUtility.send_dialogue_message(message_on_send)
	
	if (SceneManager.current_game_state == SceneManager._current_game_state.game):
		GlobalSetting.is_refresh_game = true
	
func _on_send_message_listen(_message):
	message_input.text = _message
	_on_send_message()

func _on_send_message_from_ai_listen(_message, _is_rich):
	if (_is_rich):
		_generate_ai_message_rich(_message)
	else:
		_generate_ai_message(_message)

var http_resend_number = 2
var http_resend_max_count = 2
func _on_ai_message_receive(_status, _data):
	print(_data, _status)
	if (_status == "Failure"):
		http_resend_number += 1
		if (http_resend_number <=http_resend_max_count):
			NetworkUtility.send_dialogue_message(message_on_send)
		else:
			http_resend_number = 2
			_generate_ai_message("Sorry. We don't understand your request. Please try to rephrase it.")
#			_generate_ai_message(String(_data[0]))
	elif (_status == "-1"):
		_generate_ai_message(String(_data))
	elif (_status == "OK"):
		http_resend_number = 0
		var ai_message = AI.match_operation(_data)
		if (ai_message == ""): return
		_generate_ai_message(ai_message)
	elif (_status == "Abnormal"):
		_generate_ai_message(_data)

# 网络或者其他错误消息的接收
func on_request_response(_message: String):
	printerr("An error callback was received: ", _message)
	_generate_ai_message(_message)

# 下载
func on_download_response(_status, _data):
	cloud_tips.freee()
	if (_status == "OK"):
		var game_file = _data.get("game-file")
		if(GameManager.load_sharing_data(game_file)):
			load_message_tips("Load Successful")
		else:
			printerr("File parsing failure")
			load_message_tips("File parsing failure")
	else:
		printerr("Load Failed: "+ String(_status))
		load_message_tips("Load Failed: "+ String(_status))
# 上传
func on_upload_response(_status, _data):
	if (_status == "OK"):
		cloud_tips.open(cloud_tips._open_type.upload)
		cloud_tips.set_key(_data)
	elif (_status == "update"):
		cloud_tips.freee()
		load_message_tips(String(_data))
	else:
		printerr("Save Failed: "+ String(_status))
		cloud_tips.freee()
		load_message_tips("Save Failed: "+ String(_status))

func _generate_ai_message(_message :String):
	var ai_words = load("res://Res/Prefabs/AI/AiWords.tscn").instance()
	var message_lab = ai_words.get_node("PanelContainer/Message")
	message_lab.text = _message
	if (len(_message) >40):
		message_lab.autowrap = true
		message_lab.rect_min_size.x = 950
	if (GlobalSetting.is_show_play_game_in_ai_words == true):
		GlobalSetting.is_show_play_game_in_ai_words = false
		message_lab.text +="                    "
		if (_message == "Please edit in the game"):
			var go = message_lab.get_node("Go")
			go.connect("button_down", self, "_on_play_game_in_edit")
			go.visible = true
		else:
			var play = message_lab.get_node("Play")
			play.connect("button_down", self, "_on_play_game")
			play.visible = true
	if (GlobalSetting.is_show_tips_in_ai_words == true):
		GlobalSetting.is_show_tips_in_ai_words = false
		var tips = message_lab.get_node("Tips")
		tips.visible = true
		var tips_icon = ResourceLoader.load("res://Src/images/OneKeys/{0}".format({"0" :GlobalSetting.load_tips_texture_name}))
		tips.icon = tips_icon

	_add_talk_content(ai_words)

func _generate_ai_message_rich(_message :String):
	#20
	var ai_words = load("res://Src/prefabs/AI/AiWordsRich.tscn").instance()
	var message_lab = ai_words.get_node("PanelContainer/Message")
	message_lab.bbcode_text = _message
	
	if (GlobalSetting.is_show_play_game_in_ai_words == true):
		GlobalSetting.is_show_play_game_in_ai_words = false
		message_lab.append_bbcode  ("                  ")
		var play = message_lab.get_node("Play")
		play.connect("button_down", self, "_on_play_game")
		play.visible = true
	if (GlobalSetting.is_show_tips_in_ai_words == true):
		GlobalSetting.is_show_tips_in_ai_words = false
		var tips = message_lab.get_node("Tips")
		tips.visible = true
		var tips_icon = ResourceLoader.load("res://Src/images/OneKeys/{0}".format({"0" :GlobalSetting.load_tips_texture_name}))
		tips.icon = tips_icon

	_add_talk_content(ai_words)

func _on_play_game():
	SceneManager.scene_skip("res://Scenes/GameScene.tscn", SceneManager._current_game_state.game)
func _on_play_game_in_edit():
	GlobalSetting.is_skip_edit_scene = true
	SceneManager.scene_skip("res://Scenes/GameScene.tscn", SceneManager._current_game_state.game)

func _on_quit_game():
	if (SceneManager.current_game_state == SceneManager._current_game_state.ui):
		HtmlPluginManager.quit_game()
	elif (SceneManager.current_game_state == SceneManager._current_game_state.game):
		self.visible = false
		call_deferred("_wait_one_frame")

func _wait_one_frame():
	if (GlobalSetting.is_refresh_game):
		GlobalSetting.is_refresh_game = false
		SceneManager.scene_skip("res://Scenes/GameScene.tscn", SceneManager._current_game_state.game)
	else:
		GlobalSetting.game_start()

var is_select_game_type = false
#假装搜索游戏中
func game_of_searching(_is_select_game_type = false):
	is_select_game_type = _is_select_game_type
	var ai_loading = load("res://Res/Prefabs/AI/AiLoading.tscn").instance()
	ai_loading.connect("_event_timeout_3", self, "_on_ai_loading_timeout_3")
	ai_loading.get_node("PanelContainer/Message").text = "Searching for compatible game genres."
	_add_talk_content(ai_loading)
func _on_ai_loading_timeout_3():
	if (is_select_game_type == true):
		var game_example = load("res://Res/Prefabs/AI/GameExample.tscn").instance()
		_add_talk_content(game_example)
	else:
		var game_play = load("res://Res/Prefabs/AI/GamePlay.tscn").instance()
		_add_talk_content(game_play)



