extends Panel

var key_label
var copy_btn

var paste_btn
var confirm_btn
var key_text_edit

var wait_panel

enum _open_type{
	upload,
	download
}

func open_wait():
	wait_panel = self.get_node("wait")
	wait_panel.visible = true

func _process(delta):
	if (wait_panel && wait_panel.visible):
		wait_panel.rect_rotation +=10

func set_key(_key):
	key_label.text = _key

func open(_type):
	if (wait_panel):
		wait_panel.visible = false
	if (_type == _open_type.upload):
		var key_panel = self.get_node("KeyPanel")
		key_label = key_panel.get_node("Key")
		copy_btn = key_panel.get_node("Copy")
		copy_btn.connect("button_down", self, "on_copy_key")
		key_panel.visible = true
	elif (_type == _open_type.download):
		var input_key_panel = self.get_node("InputKey")
		key_text_edit = input_key_panel.get_node("Key")
		paste_btn = input_key_panel.get_node("Paste")
		paste_btn.connect("button_down", self, "on_paste_key")
		confirm_btn = input_key_panel.get_node("Confirm")
		confirm_btn.connect("button_down", self, "on_download_file_by_key")
		PluginManager.connect("_event_text_copied", self, "on_text_copied")
		input_key_panel.visible = true

func on_copy_key():
	var text = key_label.text
	if (GameSetting.current_platform == "Android"):
		PluginManager.copy_text_to_clipboard(text)
	elif (GameSetting.current_platform == "Windows"):
		OS.set_clipboard(text)
	elif (GameSetting.current_platform == "iOS"):
		PluginManager.copy_text_to_clipboard_ios(text)
	elif (GameSetting.current_platform == "HTML5"):
		HtmlPluginManager.copy_text(text)

	GameSetting.ai_panel.load_message_tips("Copy Success")
	self.queue_free()

func on_paste_key():
	if (GameSetting.current_platform == "Android"):
		PluginManager.copy_clipboard_to_text()
	elif (GameSetting.current_platform == "Windows"):
		on_text_copied(OS.get_clipboard())
	elif (GameSetting.current_platform == "iOS"):
		PluginManager.copy_clipboard_to_text_ios()
	elif (GameSetting.current_platform == "HTML5"):
		HtmlPluginManager.pause_text()
func on_text_copied(_text):
	 key_text_edit.text = _text
func on_download_file_by_key():#
	var key = key_text_edit.text
	key = key.replace(" ", "")
	if (key == ""):
		self.queue_free()
		return
	if (check_file_temp(key)):
		#加载open_wait()  等待5s
		self.get_node("InputKey").visible = false
		open_wait()
		var timer = yield(get_tree().create_timer(4), "timeout")
		
		GameManager.load_sharing_data_by_path(temp_file_path +key +".json")
		GameSetting.ai_panel.load_message_tips("Load Successful")
		freee()
	else:
		NetworkUtility.download_content_by_code(key)
		self.get_node("InputKey").visible = false
		open_wait()

var temp_file_path = "res://Res/file_temp/"
func check_file_temp(_key)-> bool:
	print(_key)
	var dir = Directory.new()
	if (dir.open(temp_file_path) != OK):
		return false
	dir.list_dir_begin()
	var file_name_found = false
	 # 遍历文件夹中的所有文件
	while true:
		var file_name_in_folder = dir.get_next()
		
		# 如果没有更多文件，则退出循环
		if file_name_in_folder == "":
			break
		
		# 去掉文件名的后缀
		var file_name_without_extension = file_name_in_folder.get_file().get_basename()
		
		# 检查是否有文件名匹配
		if file_name_without_extension == _key:
			file_name_found = true
			break
	dir.list_dir_end()
	return file_name_found
	

func freee():
	self.queue_free()

