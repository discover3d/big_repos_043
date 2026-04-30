extends Node

func _ready():
	js_event_register()

var _load_pic_callback_ref
var _load_music_callback_ref
var _pause_text_callback_ref
var _user_input_callback_ref
var _get_game_info_callback_ref
var _play_similar_game_callback_ref

func js_event_register():
	_load_pic_callback_ref = JavaScript.create_callback(self, "on_image_selected_callback")
	_load_music_callback_ref = JavaScript.create_callback(self, "on_music_selected_callback")
	_pause_text_callback_ref = JavaScript.create_callback(self, "on_pause_text_callback")
	_user_input_callback_ref = JavaScript.create_callback(self, "on_user_input_callback")
	_get_game_info_callback_ref = JavaScript.create_callback(self, "on_get_game_info_callback")
	_play_similar_game_callback_ref = JavaScript.create_callback(self, "on_play_similar_game_callback")
func connect_open_ablum_callback():
	var window = JavaScript.get_interface("window")
	window.WebViewMessage.clear("open-album")
	window.WebViewMessage.on("open-album", _load_pic_callback_ref)
func open_ablum():
	connect_open_ablum_callback()
	# 定义一个JavaScript回调函数来接收图片路径
	 # 发送消息到uniapp
	var js_code = """
		var message = {
			action: 'open-album',
			count: 1,
			enableCamera: false,
		};
		uni.postMessage({ data: message });
	"""
	JavaScript.eval(js_code)
func on_image_selected_callback(_event):
	var data = JSON.parse(_event).result[0]
	if (data.success == false): return
	var file_data = data.files[0].split(",")[1]
	FileUtility.load_image_from_base64(file_data)

func connect_load_music_callback():
	if (OS.get_name() == "Windows"): return

	var window = JavaScript.get_interface("window")
	window.WebViewMessage.clear("request-file-system")
	window.WebViewMessage.on("request-file-system", _load_music_callback_ref)
func load_music_file():
	connect_load_music_callback()
	var js_code = """
		var message = {
			action: 'request-file-system',
			type: 'audio',
		};
		uni.postMessage({ data: message });
	"""
	JavaScript.eval(js_code)
func on_music_selected_callback(_event):
	FileUtility.load_audio_from_base64(_event)

func copy_text(_text):
	var js_code = """
		var message = {
			action: 'copy-to-clipboard',
			text: '%s',
		};
		uni.postMessage({ data: message });
	""" %String(_text)
	JavaScript.eval(js_code)

func connect_pause_text_callback():
	if (OS.get_name() == "Windows"): return

	var window = JavaScript.get_interface("window")
	window.WebViewMessage.clear("get-clipboard-data")
	window.WebViewMessage.on("get-clipboard-data", _pause_text_callback_ref)
func pause_text():
	connect_pause_text_callback()
	var js_code = """
		var message = {
			action: 'get-clipboard-data',
		};
		uni.postMessage({ data: message });
	"""
	JavaScript.eval(js_code)
func on_pause_text_callback(_event):
	var data = JSON.parse(_event).result[0]
	var user_pause = ""
	if (data.success == true):
		user_pause = data.text
	PluginManager.emit_signal("_event_text_copied", user_pause)

func call_window_prompt(_title = "", _content = ""):
	if (OS.get_name() != "HTML5"): return
	var window = JavaScript.get_interface("window")
	var user_input = window.prompt(_title, _content)
	print(user_input)
	if (user_input == null):
		return ""
	return user_input

func connect_user_input_callback():
	if (OS.get_name() == "Windows"): return
	var window = JavaScript.get_interface("window")
	window.godotUserInput = _user_input_callback_ref

var label
func show_virtual_keyboard(_label):
	if (OS.get_name() != "HTML5"): return
	label = _label
	connect_user_input_callback()
	JavaScript.eval("userInput();", true)
#	var window = JavaScript.get_interface("window")
#	window.uploadFile()
func on_user_input_callback(_user_input):
	label.text = _user_input[0]

func quit_game():
	var js_code = """
		var message = {
			action: 'navigate-back',
		};
		uni.postMessage({ data: message });
	"""
	JavaScript.eval(js_code)

signal _event_get_game_info
func connect_equest_game_code_callback():
	if (OS.get_name() == "Windows"): return

	var window = JavaScript.get_interface("window")
	window.WebViewMessage.clear("get-game-info")
	window.WebViewMessage.on("get-game-info", _get_game_info_callback_ref)
func request_game_info():
	connect_equest_game_code_callback()
	var js_code = """
		var message = {
			action: 'get-game-info',
		};
		uni.postMessage({ data: message });
	"""
	JavaScript.eval(js_code)
func on_get_game_info_callback(_event):
	var data = JSON.parse(_event).result[0]
	emit_signal("_event_get_game_info", data)
func on_play_similar_game_callback(_event):
	var data = JSON.parse(_event).result[0]
	var game_code = ""
	if (data.success == true):
		game_code = data.code
	
	print(game_code)
	if (game_code == ""): quit_game()
	
	emit_signal("_play_similar_game_callback_ref", game_code)
func open_play_another_game():
	var js_code = """
		var message = {
			action: 'play-another-game',
		};
		uni.postMessage({ data: message });
	"""
	JavaScript.eval(js_code)
func open_play_similar_game():
	var js_code = """
		var message = {
			action: 'play-similar-game',
		};
		uni.postMessage({ data: message });
	"""
	JavaScript.eval(js_code)
