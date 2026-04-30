extends Node

func _ready():
	refresh()

func refresh():
	var copy_child = self.get_node("ScrollContainer/GridContainer/Panel")
	
	var child_parent = self.get_node("ScrollContainer/GridContainer")
	var child_count = child_parent.get_child_count()
	var max_val = max(WatermelonData.property_dic.size(), child_count)
	for k in max_val:
		var child = null
		if (k >=WatermelonData.property_dic.size()):
			child_parent.get_child(k).visible = false
			return
		elif (k >=child_count):
			child = copy_child.duplicate()
			child_parent.add_child(child)
		else:
			child = child_parent.get_child(k)
		
		child.visible = true
		var watermelon_info = WatermelonData.get_info_by_id(k)
		child.get_node("TextureRect").texture = ResourceManager.load(watermelon_info.get("name"), watermelon_info.get("pic"))
		
