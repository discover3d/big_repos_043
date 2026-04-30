extends Node

func _init():
	network_init()
	init_request_entity()

func network_init():
	init_network_config()
	init_network_request()

# ----network配置类
var network_config: NetworkConfig = null
func init_network_config():
	network_config = NetworkConfig.new()

# ----network请求类
var network_request_ai_dialogue: NetworkRequestAIDialogue = null
var network_request_download: NetworkRequestDownload = null
var network_request_upload: NetworkRequestUpload = null

# network统计数据类
var network_request_load_game_statistics: NetworkRequestLoadGameStatistics = null
var network_request_play_game_statistics: NetworkRequestPlayGameStatistics = null
var network_request_game_difficulty_statistics :NetworkRequestGameDifficultyStatistics = null
# ----

func init_network_request():
	network_request_ai_dialogue = NetworkRequestAIDialogue.new()
	network_request_ai_dialogue.init()
	network_request_download = NetworkRequestDownload.new()
	network_request_download.init()
	network_request_upload = NetworkRequestUpload.new()
	network_request_upload.init()
	network_request_load_game_statistics = NetworkRequestLoadGameStatistics.new()
	network_request_load_game_statistics.init()
	network_request_play_game_statistics = NetworkRequestPlayGameStatistics.new()
	network_request_play_game_statistics.init()
	network_request_game_difficulty_statistics = NetworkRequestGameDifficultyStatistics.new()
	network_request_game_difficulty_statistics.init()

# ----事件
# network请求的响应 （只发送失败的响应）
signal _event_request_response
signal _event_dialogue_response
signal _event_download_response
signal _event_upload_response

# ----请求类型
enum _request_type{
	dialogue  =1,
	upload = 2,
	download,
	statistics
}
var last_request_type
func set_last_request_type(_type):
	last_request_type = _type

#公共头
const common_headers = ["Content-Type: application/json"]

# 请求操作实体
var http_request: HTTPRequest
var http_client: HTTPClient
# 初始化
func init_request_entity():
	http_request = HTTPRequest.new()
	self.add_child(http_request)
	http_request.connect("request_completed", self, "on_request_completed")
	http_client = HTTPClient.new()

# 设置请求超时时间
func set_request_timer(_timer):
	http_request.timeout = _timer
# 结束请求
func cancel_request():
	http_request.cancel_request()
		
# 当前操作是否完成
var is_completed = true
func request_again_is_can():
	return is_completed

# ============ 对外请求接口
# 发送对话请求
func send_dialogue_message(_message: String):
	network_request_ai_dialogue.send_message(_message)
func download_content_by_code(_code: String):
	network_request_download.download(_code)
func upload_content(_content):
	network_request_upload.upload(_content)

# 发送统计数据请求
func send_load_game_statistics(_body: Dictionary):
	network_request_load_game_statistics.send_message(_body)
func send_play_game_statistics(_body: Dictionary):
	network_request_play_game_statistics.send_message(_body)
func send_game_difficulty_statistics(_body: Dictionary):
	network_request_game_difficulty_statistics.send_message(_body)

# --------请求发送 start-------
## post请求
func start_post_request(_headers, _body, _url):
	is_completed = false
	print("post request url = " + _url)
	var error = http_request.request(_url, _headers, true, HTTPClient.METHOD_POST, _body)
	if error != OK:
			push_error("An error occurred in the HTTP request." +str(error))

func start_post_request_raw(_headers: PoolStringArray, _request_data_raw: PoolByteArray, _url):
	is_completed = false
	print("post request url = " + _url)
	var error = http_request.request_raw(_url, _headers, true, HTTPClient.METHOD_POST, _request_data_raw)
	if error != OK:
			push_error("An error occurred in the HTTP request." +str(error))

## get请求
func start_get_request(_headers, _url):
	is_completed = false
	print("get request url = " + _url)
	var error = http_request.request(_url, _headers, true, HTTPClient.METHOD_GET)
	if error != OK:
			push_error("An error occurred in the HTTP request." +str(error))
		
# --------请求发送 end-------

# 由AI返回 用来提供给用户
var response_desc = ""  
func set_response_desc(_desc):
	response_desc = _desc

# ---- http request 回调
func on_request_completed(_result, _response_code, _headers, _body):
	print("http callback result:", _result)
	if (is_completed): return
	is_completed = true
	cancel_request()
	if (_result != OK):
		printerr("error http callback result:", _result)
		if (_result == HTTPRequest.RESULT_TIMEOUT):  #超时
			emit_signal("_event_request_response", "Server response timeout")
		else:
			emit_signal("_event_request_response", "Error return" +str(_result))
		return
	if (_response_code == 200):
		var data = _body.get_string_from_utf8()
		if (last_request_type == _request_type.dialogue):
			network_request_ai_dialogue.response(data)
		elif (last_request_type == _request_type.upload):
			network_request_upload.response(data)
		elif (last_request_type == _request_type.download):
			network_request_download.response(data)
		elif (last_request_type == _request_type.statistics):
			print(data)
			pass
	else:
		printerr("error http callback response code:", _response_code)
		if (last_request_type == _request_type.dialogue):
			emit_signal("_event_request_response", "Error callback" +str(_response_code))
		elif (last_request_type == _request_type.upload):
			emit_signal("_event_upload_response", String(_response_code), null)
		elif (last_request_type == _request_type.download):
			emit_signal("_event_download_response", String(_response_code), null)
		elif (last_request_type == _request_type.statistics):
			print(_body)

func encode_json_to_url(json_data: Dictionary) -> String:
	# 将JSON字典转换为字符串
	var json_string := JSON.print(json_data)
	# 使用http_escape对字符串进行URL编码
	var encoded_string := json_string.http_escape()
	return encoded_string
