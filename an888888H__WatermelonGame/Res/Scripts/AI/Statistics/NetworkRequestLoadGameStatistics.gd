class_name NetworkRequestLoadGameStatistics extends Node

var request_timer = 30

func init():
	pass

#_body结构 {"gid", "frontend_version", "h5_version", "h5_loading_time", "gamefile_downloading_seconds", "gamefile_loading_seconds"}
func send_message(_body: Dictionary):
	if (!NetworkUtility.request_again_is_can()): return
	NetworkUtility.set_request_timer(request_timer)
	var body = build_load_game_body(_body)
	var headers = build_load_game_headers()
	var url = build_load_game_url()
	NetworkUtility.set_last_request_type(NetworkUtility._request_type.statistics)
	NetworkUtility.start_post_request(headers, body, url)

func build_load_game_url() -> String:
	# 定义基础 URL
	var base_url = NetworkConfig.url_load_game_statistics_dev_list[0]
	 # 构建完整的 URL
	var url = base_url
	return url

func build_load_game_body(_body):
	var body = {}
	body["gid"] = _body.get("gid")
	body["frontend_version"] = _body.get("frontend_version")
	body["h5_version"] = _body.get("h5_version")
	body["h5_loading_seconds"] = _body.get("h5_loading_seconds")
	body["gamefile_downloading_seconds"] = _body.get("gamefile_downloading_seconds")
	body["gamefile_loading_seconds"] = _body.get("gamefile_loading_seconds")
	return JSON.print(body)

func build_load_game_headers():
	return [
		"accept: application/json",
		"Content-Type: application/json",
		"token:" +GameSetting.user_token,
		"Authorization: Bearer " + NetworkConfig.request_token,
	]


