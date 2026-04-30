extends Node

var table_path = "res://Res/Table/TablePath.json"
var table_path_dic = {}
func init():
	table_path_dic = FileUtility.read_file_json_of_dic(table_path)

func get_path_by_name(_name):
	if (table_path_dic.size() == 0):
		init()
	return table_path_dic.get(_name)
func get_user_path_by_name(_name):
	if (table_path_dic.size() == 0):
		init()
	if (table_path_dic.get(_name) == null): return null
	return OS.get_user_data_dir() +table_path_dic.get(_name)

#游戏版本管理
var user_config
var config
var help_info #帮助文本 暂时扔这了
func _init():
	var config_path_by_user = get_user_path_by_name("user_config")
	user_config = FileUtility.read_file_json_of_dic(config_path_by_user)
	var console = JavaScript.get_interface("console")
	var config_path = get_path_by_name("config")
	config = FileUtility.read_file_json_of_dic(config_path)
	var help_path = get_path_by_name("help_info")
	help_info = FileUtility.read_file_json_of_array(help_path)
	help_info.shuffle()
	#用户文件夹下没有目录创建一个目录
	if (user_config.size() == 0 ||
		user_config.get("versions") < config.get("versions")):
		FileUtility.create_file_json(config_path_by_user)
		FileUtility.copy_data_json(config_path, config_path_by_user)
		is_versions_change = true
	if (is_versions_change):
		update_data()
#	update_data()
var is_versions_change = false
func versions_change() ->bool:
	return is_versions_change

func get_h5_version():
	return config.get("h5_version")

const one_day_unix_time = 86400  #一天
func is_popup_full_name_panel() ->bool:
	var full_name_timer = user_config.get("full_name_timer")
	if (full_name_timer == null):
		FileUtility.create_file_json(get_user_path_by_name("user_config"))
		FileUtility.copy_data_json(get_path_by_name("config"), get_user_path_by_name("user_config"))
		user_config = FileUtility.read_file_json_of_dic(get_user_path_by_name("user_config"))
		return is_popup_full_name_panel()

	var current_time = OS.get_unix_time()
	if (full_name_timer == 0):
		user_config["full_name_timer"] = current_time
		FileUtility.write_file_by_json(get_user_path_by_name("user_config"), JSON.print(user_config, "\t"))
		return true
	var seconds_passed = current_time -full_name_timer
	if (seconds_passed >=one_day_unix_time):
		user_config["full_name_timer"] = current_time
		FileUtility.write_file_by_json(get_user_path_by_name("user_config"), JSON.print(user_config, "\t"))
		return true
	return false
func get_full_name():
	return user_config.get("full_name")
func set_full_name(_full_name):
	user_config["full_name"] = _full_name
	FileUtility.write_file_by_json(get_user_path_by_name("user_config"), JSON.print(user_config, "\t"))

func update_data():
	update_watermelon_data()
	update_prop_data()
	update_compound_watermelon_data()
	update_watermelon_pool_data()
#
	update_game_setting_data()

func file_update(_name, _user_name):
	var path = get_path_by_name(_name)
	var user_path = get_user_path_by_name(_user_name)
	FileUtility.create_file_json(path)
	FileUtility.copy_data_json(path, user_path)
func update_watermelon_data():
	file_update("watermelon", "user_watermelon")
func update_prop_data():
	file_update("prop", "user_prop")
func update_game_setting_data():
	file_update("game_setting", "user_game_setting")
func update_compound_watermelon_data():
	file_update("compound_watermelon", "user_compound_watermelon")
func update_watermelon_pool_data():
	file_update("watermelon_pool", "user_watermelon_pool")


