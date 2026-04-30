extends Node

enum _open_type{
	materials = 1,
	products = 2
}
var open_type

var item_path = "res://Res/Prefabs/UI/CompoundEditItem.tscn"
var content_path = "res://Res/Prefabs/UI/CompoundEditContent.tscn"
var copy_texture

var item_parent

var compound_panel
var info
var materials_info
var products_info

signal _event_add_compound
signal _evnet_remove_compound

func init():
	self.connect("_event_add_compound", self, "on_add_compound")
	self.connect("_evnet_remove_compound", self, "on_remove_compound")
	
	item_parent = self.get_node("Panel/ScrollContainer/GridContainer")
	if (open_type == _open_type.materials):
		info = materials_info.duplicate()
		self.get_node("Panel/Label").text = "Choose materials"
		var h_box_container2 = self.get_node("Panel/TextureRect/HBoxContainer2")
		for k in h_box_container2.get_children():
			k.visible = true
		
	elif(open_type == _open_type.products):
		info = products_info
		self.get_node("Panel/Label").text = "Choose products"
		var h_box_container2 = self.get_node("Panel/TextureRect/HBoxContainer2")
		h_box_container2.get_child(0).visible = true
		var h_box_container = self.get_node("Panel/TextureRect/HBoxContainer")
		h_box_container.alignment = BoxContainer.ALIGN_CENTER
	refresh_content()
	self.get_node("Panel/Cancel").connect("button_down", self, "on_cancel")
	self.get_node("Panel/OK").connect("button_down", self, "on_ok")
	
	for k in WatermelonData.property_dic:
		var item = load(item_path).instance()
		call_deferred("set_parent", item_parent, item)
		item.info = k
		item.compound_edit = self
		item.init()

func refresh_content():
	var content_parent = self.get_node("Panel/TextureRect/HBoxContainer")
	var max_num = 0
	var info_size
	if (open_type == _open_type.materials):
		info_size = info.size()
	elif(open_type == _open_type.products):
		info_size = 1
	max_num = max(content_parent.get_child_count(), info_size)
	for k in max_num:
		var content_obj
		if (k >=info_size):
			content_parent.get_child(k).visible = false
			continue
		elif (k >=content_parent.get_child_count()):
			content_obj = load(content_path).instance()
			call_deferred("set_parent", content_parent, content_obj)
		else:
			content_obj = content_parent.get_child(k)
		content_obj.visible = true
		var watermelon_info
		if (open_type == _open_type.materials):
			watermelon_info = WatermelonData.get_info_by_id(int(info[k]))
		elif(open_type == _open_type.products):
			watermelon_info = WatermelonData.get_info_by_id(int(info))
		if (watermelon_info == null):
			content_obj.visible = false
			continue
		content_obj.info = watermelon_info
		content_obj.index = k
		content_obj.compound_edit = self
		content_obj.init()

func set_parent(_parent, _child):
	_parent.add_child(_child)

func on_cancel():
	self.queue_free()
func on_ok():
	if (open_type == _open_type.materials):
		if (info.size() <=1):
			GameSetting.ai_panel.load_message_tips("At least two are required for synthesis")
			self.queue_free()
			return
		if (CompoundWatermelonData.check_can_modify_materials(materials_info, products_info, info)):
			CompoundWatermelonData.change_materials(materials_info, products_info, info)
		else:
			GameSetting.ai_panel.load_message_tips("already exist")
	elif (open_type == _open_type.products):
		if (CompoundWatermelonData.check_can_modify_products(materials_info, products_info, info)):
			CompoundWatermelonData.change_products(materials_info, products_info, info)
		else:
			GameSetting.ai_panel.load_message_tips("already exist")

	compound_panel.emit_signal("_event_refresh")
	self.queue_free()

func on_add_compound(_id):
	if (open_type == _open_type.materials):
		if (info.size() >=5):
			GameSetting.ai_panel.load_message_tips("reach the ceiling")
			return
		print(info)
		if (info[0] == -1): info[0] = _id
		else: info.append(_id)
		print(info)
	elif(open_type == _open_type.products):
		info = _id
	refresh_content()
func on_remove_compound(_index, _id):
	if (open_type == _open_type.materials):
		info.remove(_index)
		if (info.size() == 0):
			info = [-1]
	elif(open_type == _open_type.products):
		info = -1
	refresh_content()
