extends "res://Res/Scripts/Data/GameData.gd"

func init():
	SceneManager.connect("_event_scene_skip", self, "on_scene_skip")
	init_data()

func init_data():
	user_path = TableManager.get_user_path_by_name("user_compound_watermelon")
	property_dic = FileUtility.read_file_json_of_dic(user_path)

func check_can_modify_products(_materials_info, _products_info, _after_products):
	if (_products_info =="-1"): return true
	var val = property_dic.get(str(_after_products))
	if (val == null): return true
	for k in val:
		if (Utility.array_equivalence(k, _materials_info)): return false
	return true
func check_can_modify_materials(_materials_info, _products_info, _after_materials):
	var copy_materials = _after_materials.duplicate()
	for k in property_dic:
		var val = property_dic[k]
		for kk in val:
			if (Utility.array_equivalence(kk, copy_materials)): return false
	return true

func add_empty_data():
	if (property_dic.has("-1")): return false
	var list = [[-1]]
	property_dic["-1"] = list
	save_data()
	return true

#func check_can_compound(_id_a, _id_b):
#	if (!property_dic.has(_id_a)): return "-1"
#	var val = property_dic.get(_id_a)
#	if (!val.has(_id_b)): return "-1"
#	return val.get(_id_b)

func change_products(_materials_info, _products_info, _after_products):
	var val = property_dic.get(str(_products_info))
	var index = 0
	for k in val:
		if (Utility.array_equivalence(k, _materials_info)): break
		index +=1

	if (property_dic.get(str(_after_products)) == null):
		property_dic[str(_after_products)] = [_materials_info]
	else:
		property_dic.get(str(_after_products)).insert(0, _materials_info)
	
	val.remove(index)
	if (val.size() <=0):
		property_dic.erase(_products_info)
	save_data()

func change_materials(_materials_info, _products_info, _after_materials):
	var val = property_dic.get(str(_products_info))
	var index = 0
	for k in val:
		if (Utility.array_equivalence(k, _materials_info)): break
		index +=1
	val[index] = _after_materials
	save_data()

func remove_a_piece_of_data(_materials_info, _products_info):
	var val = property_dic.get(str(_products_info))
	var index = 0
	for k in val:
		if (Utility.array_equivalence(k, _materials_info)): break
			
	val.remove(index)
	if (val.size() <= 0):
		property_dic.erase(str(_products_info))
	save_data()

var compound_formula = {}
func get_compound_formula_by_id(_id):
	if (compound_formula.has(_id)):
		return compound_formula.get(_id)

	var dic = {}
	for k in property_dic:
		if (k == "-1"): continue
		var val = property_dic[k]
		var arr = []
		for kk in val:
			if (kk.has(float(_id))):
				arr.append(kk)
				get_adjoin_id(kk, _id)
		if (arr.size() >0):
			dic[k] = arr
	
	compound_formula[_id] = dic
	return dic
var adjoin_id = {}
func get_adjoin_id(_arr, _id):
	var arr = []
	if(adjoin_id.has(_id)):
		arr = adjoin_id.get(_id)

	var index = 0
	for k in _arr:
		if (float(_id) != k):
			index +=1
			continue
		if (index <=0):
			index +=1
			continue
		var left = _arr[index -1]
		if (!arr.has(left)):
			arr.append(left)
		if (index >=_arr.size() -1):
			index +=1
			continue
		var right = _arr[index +1]
		if (!arr.has(right)):
			arr.append(right)
	
	adjoin_id[_id] = arr
func get_adjoin_by_id(_id):
	if (adjoin_id.has(_id)):
		return adjoin_id.get(_id)
	return {}

func on_scene_skip(_game_type):
	compound_formula.clear()

func check_can_compound(_arr):
	for k in property_dic:
		var val = property_dic.get(k)
		for kk in val:
			if (Utility.array_equivalence(kk, _arr)):
				return k
	return ""
