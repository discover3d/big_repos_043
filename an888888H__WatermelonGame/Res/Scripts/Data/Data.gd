extends Node

var user_path
var property_dic = {}

func save_data():
	FileUtility.write_file_by_json(user_path, JSON.print(property_dic, "\t"))
func modify_data(_property_name, _val, _is_save = true):
	property_dic[_property_name] = _val

	if (_is_save):
		save_data()
