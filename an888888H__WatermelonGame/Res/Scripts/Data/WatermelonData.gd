extends "res://Res/Scripts/Data/GameData.gd"

func init():
	init_data()

func init_data():
	user_path = TableManager.get_user_path_by_name("user_watermelon")
	property_dic = FileUtility.read_file_json_of_array(user_path)

func get_info_by_id(_id):
	for k in property_dic:
		if(k.get("id") == _id):
			return k

func get_info_by_name(_name):
	for k in property_dic:
		if (k.get("name") == _name):
			return k

func change_watermelon_weight_by_id(_id, _weight =10):
	for k in property_dic:
		if (k.get("id") == _id):
			k["weight"] +=_weight
			break
	save_data()
func change_watermelon_weight_by_name(_name, _weight =10):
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
func set_watermelon_weight_by_name(_name, _weight):
	for k in property_dic:
		if (k.get("name") ==_name):
			if (_weight >100 ||_weight <0):
				return false
			k["weight"] = _weight
			break
	save_data()
	return true

func change_watermelon_size_by_name(_name, _percentage):
	for k in property_dic:
		if (k.get("name") ==_name):
			var size = k.get("size")
			size *=_percentage
			if (size >2 ||size <0.1):
				return false
			k["size"] *=_percentage
			break
	save_data()
	return true
func set_watermelon_size_by_name(_name, _size):
	for k in property_dic:
		if (k.get("name") ==_name):
			if (_size >2 ||_size <0.1):
				return false
			k["size"] =_size
			break
	save_data()
	return true

func change_watermelon_score_by_name(_name, _score):
	for k in property_dic:
		if (k.get("name") ==_name):
			k["score"] =_score
			break
	save_data()
