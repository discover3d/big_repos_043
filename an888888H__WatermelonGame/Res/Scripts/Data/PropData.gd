extends "res://Res/Scripts/Data/GameData.gd"

enum _prop_type{
	bomb = 0,
	swap_card = 1,
	lightning,
	freeze
}

func init():
	init_data()

func init_data():
	user_path = TableManager.get_user_path_by_name("user_prop")
	property_dic = FileUtility.read_file_json_of_array(user_path)

func get_info_by_id(_id):
	for k in property_dic:
		if(k.get("id") == _id):
			return k
func get_info_by_name(_name):
	for k in property_dic:
		if (k.get("name") == _name):
			return k

func change_prop_weight_by_name(_name, _weight =10):
	for k in property_dic:
		if (k.get("name") ==_name):
			var weight = k.get("weight")
			weight +=_weight
			if (_weight >100 ||_weight <0):
				return false
			k["weight"] +=_weight
			break
	save_data()
	return true

func set_prop_weight_by_name(_name, _weight):
	for k in property_dic:
		if (k.get("name") ==_name):
			if (_weight >100 ||_weight <0):
				return false
			k["weight"] =_weight
			break
	save_data()
	return true

func change_prop_count_by_id(_id, _count):
	for k in property_dic:
		if (k.get("id") ==_id):
			if (_count >99): _count = 99
			k["count"] =_count
			break
	save_data()
func change_prop_count_by_name(_name, _count):
	for k in property_dic:
		if (k.get("name") ==_name):
			if (_count >99): _count = 99
			k["count"] =_count
			break
	save_data()
func change_prop_count_multiply_by_name(_name, _multiply):
	for k in property_dic:
		if (k.get("name") ==_name):
			var count = k.get("count") *_multiply
			if (count >99): count = 99
			k["count"] =count
			break
	save_data()

func set_all_count(_count = 0):
	for k in property_dic:
		k["count"] =_count
	save_data()
func add_all_count_count(_count):
	for k in property_dic:
		var count = k.get("count") +_count
		if (count >99): count = 99
		k["count"] =count
	save_data()
func add_all_count_multiply(_multiply):
	for k in property_dic:
		var count = k.get("count") *_multiply
		if (count >99): count = 99
		k["count"] =count
	save_data()
	pass

func change_prop_area_by_name(_name, _val):
	for k in property_dic:
		if (k.get("name") ==_name):
			k["area"] =_val
			break
	save_data()
