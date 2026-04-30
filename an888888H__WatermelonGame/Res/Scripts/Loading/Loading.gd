class_name Loading extends Node

func _ready():
	connect_init()
	open_wait()
#	request_game_info()
	on_get_game_info(user_dic)

func connect_init():
	wait_panel = self.get_node("wait")
	HtmlPluginManager.connect("_event_get_game_info", self, "on_get_game_info")
	NetworkUtility.connect("_event_download_response", self, "on_download_response")

var user_dic = {
	"isCreateMode": false,
	"success": true,
	"uid":"04568a87e078ffec1f0e4454136d6e17",
	"username":"anhang_binder_test",
	"code": "0057babf9441032e72b0a8917c0c5a15",
	"token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1aWQiOiIwMDI0ZjgyZGY5IiwidXNlcm5hbWUiOiJBQkMiLCJleHAiOjE3MzMzMDE4OTV9.yJ_9gmhddkCCpROTupb7yWA-2t3-GUvHOd7yLEVtBCM",
	"frontend_version": "0.9.4",
	"h5_loading_time": 1732094408,
}

var wait_panel
func open_wait():
	wait_panel = self.get_node("wait")
	wait_panel.visible = true
func _process(delta):
	if (wait_panel && wait_panel.visible):
		wait_panel.rect_rotation +=10

func request_game_info():
	print("request game info")
	HtmlPluginManager.request_game_info()

func on_get_game_info(_game_info):
	print("game info:   " ,_game_info)
	#失败直接退出游戏
	if (!_game_info.success):
		HtmlPluginManager.quit_game()
		return
	save_user_info(_game_info)
	if (_game_info.isCreateMode):
		create_game()
	else:
		play_game(_game_info.code)

# 管理用户数据
func save_user_info(_info):
	# 解码token 得到里面的username 和 uid
	var jwt_decoder: JWTDecoder = JWT.decode(_info.token)
	var user_id = jwt_decoder.get_claims().uid
	var user_name = jwt_decoder.get_claims().username
	GameSetting.set_user_info(user_id, user_name, _info.token)
	GameSetting.frontend_version = _info.get("frontend_version")
	GameSetting.h5_loading_time = Time.get_unix_time_from_system() -_info.get("h5_loading_time")

# 创建游戏
func create_game():
	TableManager.update_data()
	GameSetting.init_data()
	GameSetting.create_game = true
	SceneManager.scene_skip(SceneManager.game_main_scene_path, SceneManager._current_game_state.game)

var start_load_unix_timestamp = 0
# 玩游戏
func play_game(_game_code):
	print(_game_code)
	GameSetting.create_game = false
	GameSetting.game_code = _game_code
	NetworkUtility.download_content_by_code(_game_code)
	start_load_unix_timestamp = Time.get_unix_time_from_system()

func on_download_response(_status, _data):
	if (_status == "OK"):
		var game_file = _data.get("game-file")
		if(GameManager.load_sharing_data(game_file)):
			GameSetting.download_game_data_time = Time.get_unix_time_from_system() -start_load_unix_timestamp
			#把统计到的加载数据进行发送
			send_load_game_statistics()
			#场景跳转
			SceneManager.scene_skip(SceneManager.game_main_scene_path, SceneManager._current_game_state.game)
		else:
			printerr("File parsing failure")
			HtmlPluginManager.quit_game()
	else:
		printerr("Load Failed: "+ String(_status))
		HtmlPluginManager.quit_game()

func send_load_game_statistics():
	var send_info = {
		"gid" : GameSetting.game_code,
		"frontend_version" : GameSetting.frontend_version,
		"h5_version" : String(TableManager.get_h5_version()),
		"h5_loading_seconds": GameSetting.h5_loading_time,
		"gamefile_downloading_seconds": GameSetting.download_game_data_time,
		"gamefile_loading_seconds": GameSetting.load_game_data_time,
	}
	print("发送数据 _____")
	print(send_info)
	NetworkUtility.send_load_game_statistics(send_info)
