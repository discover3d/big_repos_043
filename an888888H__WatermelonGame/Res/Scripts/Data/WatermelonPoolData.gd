extends "res://Res/Scripts/Data/GameData.gd"

func init():
	init_data()

func init_data():
	user_path = TableManager.get_user_path_by_name("user_watermelon_pool")
	property_dic = FileUtility.read_file_json_of_dic(user_path)
	de_serialized()

var fruit_pool = []
func add_fruit_in_pool(_fruit_index):
	if (fruit_pool.has(_fruit_index)):
		return
	fruit_pool.append(_fruit_index)
	save_data()
func remove_fruit_in_pool(_fruit_index):
	if (fruit_pool.size() <=1):
		return false
	var index = 0
	for k in fruit_pool:
		if (k == _fruit_index):
			fruit_pool.remove(index)
			save_data()
			return true
		index +=1

var prop_pool = []
func add_prop_in_pool(_prop_index):
	if (prop_pool.has(_prop_index)):
		return
	prop_pool.append(_prop_index)
	save_data()
func remove_prop_in_pool(_prop_index):
	if (prop_pool.size() <=1):
		return
	var index = 0
	for k in prop_pool:
		if (k == _prop_index):
			prop_pool.remove(index)
			save_data()
			return
		index +=1

func de_serialized():
	fruit_pool = property_dic.get("fruit_pool")
	prop_pool = property_dic.get("prop_pool")




