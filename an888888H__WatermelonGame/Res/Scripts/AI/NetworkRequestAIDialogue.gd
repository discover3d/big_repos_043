class_name NetworkRequestAIDialogue extends Node
var request_timer = 30

enum _request_type {join, get_response_data}
var request_type = _request_type.join
func init():
	pass
func send_message(_message: String):
	send_http_request(_message)

func send_http_request(_str :String):
	if (!NetworkUtility.request_again_is_can()): return
	NetworkUtility.set_request_timer(request_timer)
	var headers = NetworkUtility.common_headers
	var body = build_body(_str)
	var url = get_join_request_url()
	NetworkUtility.set_last_request_type(NetworkUtility._request_type.dialogue)
	NetworkUtility.start_post_request([], body, url)
	request_type = _request_type.join

var last_session_hash = ""
func build_body(_msg: String) -> String:
	var body = {
		"data": [
			JSON.print({"user": GameSetting.user_id, "source": "_mobile_", "username": GameSetting.user_name}),
			NetworkConfig.game_genre,
			_msg,
		],
		"session_hash": FileUtility.generate_uuid(),
		"fn_index": 0,
		"trigger_id": 12
	}
	last_session_hash = body.get("session_hash")
	return JSON.print(body)

# 制作get请求
func get_response_data():
	var url = get_request_url()
	NetworkUtility.start_get_request(NetworkUtility.common_headers, url)
	request_type = _request_type.get_response_data

func get_join_request_url() -> String:
	return NetworkUtility.network_config.url_join_list[0]
func get_request_url() -> String:
	return NetworkUtility.network_config.url_list[0] +"?session_hash={session_hash}".format({"session_hash": last_session_hash})

func response(_data):
	# 第一次请求得到回调之后还需要进行get请求 根据post发送的session_hash去做get请求
	if (request_type == _request_type.join):
		get_response_data()
	elif (request_type == _request_type.get_response_data):
		var parsed_data = parse_string_data(_data)
		var json_data = parsed_data.data[0]
		var data = parse_json_data(json_data)
		if (data != null):
			var response_desc = data.get("desc")[0]
			NetworkUtility.set_response_desc(response_desc)
			NetworkUtility.emit_signal("_event_dialogue_response", data.status, data.get("result"))
		else:
			NetworkUtility.emit_signal("_event_request_response", "AI server exception")

func parse_json_data(_json) ->Dictionary:
	var json_parse_result = JSON.parse(_json)
	var parse_result = json_parse_result.result
	return parse_result
func parse_string_data(_string: String) -> Dictionary:
	var data_list = _string.split("data:")
	var results = []
	for data in data_list:
		if data.strip_edges() != "":
			var parsed_data = parse_json_data(data.strip_edges())
			if parsed_data != {}:
				results.append(parsed_data)
	# 合并所有有效的结果
	var output = {}
	for result in results:
		if result.has("output"):
			output = result.output  # 取最后一个有效的 output
			break  # 如果只关心第一个有效的 output，可以加上这句
	return output
