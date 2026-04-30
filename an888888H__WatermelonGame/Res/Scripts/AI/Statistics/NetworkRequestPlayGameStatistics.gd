class_name NetworkRequestPlayGameStatistics extends Node

var request_timer = 30

func init():
	pass

#_body结构 {"gid", "seconds", "is_game_passed = 游戏是否通关"}
func send_message(_body: Dictionary):
	if (!NetworkUtility.request_again_is_can()): return
	NetworkUtility.set_request_timer(request_timer)
	var body = build_play_game_body(_body)
	print(body)
	var headers = build_play_game_headers()
	var url = build_play_game_url()
	NetworkUtility.set_last_request_type(NetworkUtility._request_type.statistics)
	NetworkUtility.start_post_request(headers, body, url)

func build_play_game_url() -> String:
	# 定义基础 URL
	var base_url = NetworkConfig.url_play_game_statistics_dev_list[0]
	 # 构建完整的 URL
	var url = base_url
	return url

func build_play_game_body(_body):
	var body = {}
	body["gid"] = _body.get("gid")
	body["seconds"] = _body.get("seconds")
	body["is_game_passed"] = _body.get("is_game_passed")
	return JSON.print(body)

func build_play_game_headers():
	return [
		"accept: application/json",
		"Content-Type: application/json",
		"token:" +GameSetting.user_token,
		"Authorization: Bearer " + NetworkConfig.request_token,
	]



