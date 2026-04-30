extends VBoxContainer

enum _gold_type{
	fruit,
	prop,
	all
}

var bird_info_panel
var gold_type = _gold_type.fruit
func _ready():
	bird_info_panel = self.get_node("NinePatchRect3/bg4/BirdInfo")
	_refresh_gold()
	call_deferred("_refresh_size")

func _refresh_gold():
	var all_gold_info = get_gold_info()
	var bg4 = self.get_node("NinePatchRect3/bg4")
	var child_count = bg4.get_child_count()
	var max_count = max(child_count, all_gold_info.size())
#	print(max_count)
	var gold_count = all_gold_info.size()
	for k in max_count:
		var content
		if (k >= gold_count):
			bg4.get_child(k).visible = false
			continue
		elif (k >= child_count):
			content = bird_info_panel.duplicate()
			bg4.add_child(content)
		else:
			content = bg4.get_child(k)
		
		var gold_info = all_gold_info[k]
		var icon = content.get_node("Icon")
		icon.texture = ResourceManager.load(gold_info.get("name"), gold_info.get("pic"))

		var name = content.get_node("Name")
		name.text = gold_info.get("name")
		var weight = content.get_node("Weight")
		weight.text = str(gold_info.get("weight")) +"%"
		
		content.info = gold_info
		content.gold_list_obj = self

func get_gold_info():
	if (gold_type == _gold_type.fruit):
		return WatermelonData.property_dic
	elif (gold_type == _gold_type.prop):
		return PropData.property_dic
	elif (gold_type == _gold_type.all):
		var property_dic = WatermelonData.property_dic.duplicate()
		property_dic.append_array(PropData.property_dic)
		return property_dic

func _refresh_size():
	var bg4 = self.get_node("NinePatchRect3/bg4")
	var nine_patch_rect3 = self.get_node("NinePatchRect3")

	nine_patch_rect3.rect_min_size.y = bg4.rect_size.y +50
	
	
	
