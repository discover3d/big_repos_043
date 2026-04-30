extends "res://Res/Scripts/Data/GameData.gd"

signal _event_score_changed

var camera = null
var player = null
var game_ui = null
var game_ui2 = null
var scene_obj_manager = null
var obstacle = null
var condition_words_obj_manager = null
var condition_pic_obj_manager = null
var music = null
var tailor_panel = null
var ai_http = null
var ai_panel = null

var is_selectd_ui = false
func set_selected_ui(_selected):
	is_selectd_ui = _selected

# --- server
enum server_type{dev, prod}
var connect_server = server_type.dev
func is_connect_dev_server():
	return connect_server == server_type.dev
func is_connect_prod_server():
	return connect_server == server_type.prod

# ---

# --- global variable
var is_popped_game_rating = true
var create_game = true  #是否以创建模式进入游戏
var game_code = "" #"a524f95e289e34ef93c7889154e21f2a"
var frontend_version = ""  #平台版本号
var h5_loading_time = 0  #h5加载时间， (---需要平台传入入的时间戳， 将现在的时间戳 减去 平台传入的时间戳 计算具体时间)
var download_game_data_time = 0  #下载游戏数据(用户上传的数据)所需要的时间
var load_game_data_time = 0  #下载完游戏数据后 加载游戏数据所需要的时间
# 用户数据
var user_id = ""
var user_name = ""
var user_token = ""
func set_user_info(_user_id, _user_name, _user_token):
	user_id = _user_id
	user_name = _user_name
	user_token = _user_token

# ---

#game_timer
var game_timer_enable = false
func set_game_timer_endable(_enable):
	if (_enable == game_timer_enable): return
	game_timer_enable = _enable
	modify_data("game_timer_enable", _enable)
var countdown_time = 60
func set_countdown_time(_time):
	if (_time == countdown_time): return
	countdown_time = _time
	modify_data("countdown_time", _time)
func increase_countdown_time(_timer):
	countdown_time +=_timer
	if (countdown_time <30): countdown_time = 30
	modify_data("countdown_time", countdown_time)

#bg and bgmusic
var bg ="res://Res/Images/Bg/1_1.png"
func set_bg(_texture):
	bg = _texture
	modify_data("bg", FileUtility.serialized_texture(_texture))
var bg_music ="res://Res/Music/Feeling.mp3"
func set_bg_music(_music):
	bg_music = _music
	set_bg_music_enable(true)
	modify_data("bg_music", _music)
var bg_music_type = FileUtility._audio_type.mp3
func set_bg_music_type(_type):
	bg_music_type = _type
	modify_data("bg_music_type", bg_music_type)
var bg_music_enable = true
func set_bg_music_enable(_enable):
	bg_music_enable = _enable
	modify_data("bg_music_enable", bg_music_enable)

#game mode
enum _game_mode{
	basic,
	advanced,
	expert
}
var game_mode = _game_mode.basic
func set_game_mode(_mode):
	game_mode = _mode
	if(game_mode == _game_mode.basic):
		set_drop_count(1)
	elif (game_mode == _game_mode.advanced):
		set_drop_count(5)
	elif (game_mode == _game_mode.expert):
		set_drop_count(-1)
	modify_data("game_mode", game_mode)
	on_game_mode_changed(game_mode)

#winning condition
var winning_condition_enable = false
func enable_winning_condition(_enable):
	winning_condition_enable = _enable
	modify_data("enable_winning_condition", winning_condition_enable)
enum _winning_condition{
	none =0,
	score =1  #获得指定分数
#	combination =2  #合成指定物品
}
var winning_condition = _winning_condition.none
func add_winning_condition(_condition):
	winning_condition |=_condition
	modify_data("winning_condition", winning_condition)
func remove_winning_condition(_condition):
	winning_condition ^=_condition
	modify_data("winning_condition", winning_condition)
func reset_winning_condition():
	winning_condition =_winning_condition.none
	modify_data("winning_condition", winning_condition)
var winning_score = 100
func set_winning_score(_score):
	winning_score =_score
	modify_data("winning_score", winning_score)
var winning_combination = "K"
func set_winning_combination(_combination):
	winning_combination = _combination
	modify_data("winning_combination", winning_combination)
var winning_combination_count = 1
func set_winning_combination_count(_count):
	winning_combination_count = _count
	modify_data("winning_combination_count", winning_combination_count)

#death line
var death_line_default_val = 50
var death_line = 800
func increase_death_line():
	death_line -=death_line_default_val
	if (death_line <=600):
		death_line =600
	modify_data("death_line", death_line)
func decrease_death_line():
	death_line +=death_line_default_val
	if (death_line >=1000):
		death_line = 1000
	modify_data("death_line", death_line)

#drop
var drop_count = 1
func set_drop_count(_count):
	drop_count = _count
	modify_data("drop_count", drop_count)

#gravity_scale
var gravity_scale = 50
func set_gravity_scale(_gravity_scale):
	gravity_scale = _gravity_scale
	modify_data("gravity_scale", gravity_scale)

var current_platform = ""
signal _event_data_init_over
func _ready():
	OS.request_permissions()
	current_platform = OS.get_name()
	init_data()
	CompoundWatermelonData.init()
	WatermelonData.init()
	WatermelonPoolData.init()
	PropData.init()

	emit_signal("_event_data_init_over")
#
	GameManager.connect("_event_overloaded_data", self, "on_overloaded_data")
	self.connect("_event_refresh_data", self, "refresh_data")

signal _event_refresh_data
func on_overloaded_data():
	ResourceManager.remove_cache()
	refresh_data()

func refresh_data():
	init_data()
	CompoundWatermelonData.init_data()
	WatermelonData.init_data()
	WatermelonPoolData.init_data()
	PropData.init_data()

func init_data():
	user_path = TableManager.get_user_path_by_name("user_game_setting")
	property_dic = FileUtility.read_file_json_of_dic(user_path)
	de_serialized()
func de_serialized():
	game_timer_enable = property_dic.get("game_timer_enable")
	countdown_time = property_dic.get("countdown_time")
	bg = ResourceManager.load("bg", property_dic.get("bg"))
	bg_music = property_dic.get("bg_music")
	bg_music_type = property_dic.get("bg_music_type")
	bg_music_enable = property_dic.get("bg_music_enable")
	game_mode = property_dic.get("game_mode")
	winning_condition_enable = property_dic.get("enable_winning_condition")
	winning_condition = property_dic.get("winning_condition")
	winning_score = property_dic.get("winning_score")
	winning_combination = property_dic.get("winning_combination")
	death_line = property_dic.get("death_line")
	drop_count = property_dic.get("drop_count")
	gravity_scale = property_dic.get("gravity_scale")
	if (gravity_scale == null): gravity_scale = 50

func on_game_mode_changed(_mode):
	if(_mode == GameSetting._game_mode.basic):
		set_basic_mode()
	elif (_mode == GameSetting._game_mode.advanced):
		set_advanced_mode()
	elif (_mode == GameSetting._game_mode.expert):
		pass
func set_basic_mode():
	set_game_timer_endable(false)
	reset_winning_condition()
func set_advanced_mode():
	set_game_timer_endable(true)


