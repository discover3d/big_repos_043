class_name NetworkRequestGameDifficultyStatistics extends Node

var request_timer = 30

func init():
	pass

#_body结构 {"gid", "difficulty"}
func send_message(_body: Dictionary):
	if (!NetworkUtility.request_again_is_can()): return
	NetworkUtility.set_request_timer(request_timer)
	var body = build_game_difficulty_body(_body)
	var headers = build_game_difficulty_headers()
	var url = build_game_difficulty_url()
	NetworkUtility.set_last_request_type(NetworkUtility._request_type.statistics)
	NetworkUtility.start_post_request(headers, body, url)

func build_game_difficulty_url() -> String:
	# 定义基础 URL
	var base_url = NetworkConfig.url_game_difficulty_statistics_dev_url[0]
	 # 构建完整的 URL
	var url = base_url
	return url

func build_game_difficulty_body(_body):
	var body = {}
	body["gid"] = _body.get("gid")
	body["difficulty"] = _body.get("difficulty")
	return JSON.print(body)

func build_game_difficulty_headers():
	return [
		"accept: application/json",
		"Content-Type: application/json",
		"token:" +GameSetting.user_token,
		"Authorization: Bearer " + NetworkConfig.request_token,
	]
