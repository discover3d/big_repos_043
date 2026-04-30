class_name NetworkRequestDownload extends Node

var request_timer = 180

func init():
	pass

func download(_key: String):
	download_file(_key)

func download_file(_key):
	if (!NetworkUtility.request_again_is_can()): return
	NetworkUtility.set_request_timer(request_timer)
	var headers = NetworkUtility.common_headers
	var url = build_download_url(_key)
	NetworkUtility.set_last_request_type(NetworkUtility._request_type.download)
	NetworkUtility.start_get_request(headers, url)

func build_download_url(_gamecode) -> String:
	# 定义基础 URL
	var base_url = NetworkConfig.url_download_list[0]
	 # 构建完整的 URL
	var url = base_url + "?game=" + NetworkConfig.game_genre + "&token=" + NetworkConfig.request_code + "&gamecode=" + _gamecode
	return url

func response(_data):
	var parsed_data = parse_json_data(_data)
	var status = parsed_data.get("status")
	if (status == "OK"):
		var data = parsed_data.get("result")
		NetworkUtility.emit_signal("_event_download_response", status, data)
	else:
		NetworkUtility.emit_signal("_event_download_response", status, null)

func parse_json_data(_json) ->Dictionary:
	var json_parse_result = JSON.parse(_json)
	var parse_result = json_parse_result.result
	return parse_result

