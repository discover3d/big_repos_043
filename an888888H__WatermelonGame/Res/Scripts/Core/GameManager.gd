extends Node2D

signal _event_game_over

#游戏分享
func save_sharing_data():
	var path = TableManager.get_path_by_name("sharing_set")
	var packaging_set_dic = FileUtility.read_file_json_of_dic(path)
	var sharing_file_name = packaging_set_dic.get("packaging_name")
	var json_data = FileUtility.combine_json_files(sharing_file_name)
	NetworkUtility.upload_content(json_data)
	return true
signal _event_overloaded_data
func load_sharing_data(_data):
	var start_separation_unix_timestamp = Time.get_unix_time_from_system()
	if (FileUtility.separation_zip_file(_data)):
		#统计加载数据所需时间
		GameSetting.load_game_data_time = Time.get_unix_time_from_system() -start_separation_unix_timestamp
		emit_signal("_event_overloaded_data")
		return true
	return false
func load_sharing_data_by_path(_path):
	var dic = FileUtility.read_file_json_of_dic(_path)
	if (FileUtility.separation_zip_file(dic)):
		emit_signal("_event_overloaded_data")
		return true
	return false
