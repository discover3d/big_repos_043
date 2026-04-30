extends Panel

var num
var compound_panel

var materials_info = []
var products_info
var copy_texture
func load_materials():
	var h_box_con_materials = materials_btn.get_node("HBoxContainer")
	var child_count = h_box_con_materials.get_child_count()
	
	var max_num = max(materials_info.size(), child_count)
	
	if(materials_info[0] == -1):
		for k in h_box_con_materials.get_children():
			k.visible = false
		materials_btn.get_node("TextureRect").visible = true
		return
	else:
		materials_btn.get_node("TextureRect").visible = false
	
	for k in max_num:
		var materials_texture
		if (k >=materials_info.size()):
			h_box_con_materials.get_child(k).visible = false
			continue
		elif (k >=child_count):
			materials_texture = copy_texture.duplicate()
			h_box_con_materials.add_child(materials_texture)
		else:
			materials_texture = h_box_con_materials.get_child(k)
		var data = WatermelonData.get_info_by_id(int(materials_info[k]))
		var texture = ResourceManager.load(data.get("name"), data.get("pic"))
		materials_texture.visible = true
		materials_texture.texture = texture


func load_products():
	var h_box_con_products = products_btn.get_node("HBoxContainer")
	var products_texture
	
	if(products_info == "-1"):
		for k in h_box_con_products.get_children():
			k.visible = false
		products_btn.get_node("TextureRect").visible = true
		return
	else:
		products_btn.get_node("TextureRect").visible = false
	
	if (h_box_con_products.get_child_count() <=0):
		products_texture = copy_texture.duplicate()
		h_box_con_products.add_child(products_texture)
	else:
		products_texture = h_box_con_products.get_child(0)

	var data = WatermelonData.get_info_by_id(int(products_info))
	var texture = ResourceManager.load(data.get("name"), data.get("pic"))
	products_texture.texture = texture
	products_texture.visible = true

var materials_btn
var products_btn

var delete_btn


func init():
	self.get_node("Num").text = str(num)
	materials_btn = self.get_node("Materials")
	if (!materials_btn.is_connected("button_down", self ,"on_load_edit_panel_by_materials")):
		materials_btn.connect("button_down", self ,"on_load_edit_panel_by_materials")
	products_btn = self.get_node("Products")
	if (!products_btn.is_connected("button_down", self, "on_load_edit_panel_by_products")):
		products_btn.connect("button_down", self, "on_load_edit_panel_by_products")
	
	copy_texture = self.get_node("CopyTexture")
	
	delete_btn = self.get_node("Delete")
	if (!delete_btn.is_connected("button_down", self, "on_delete")):
		delete_btn.connect("button_down", self, "on_delete")
	
	load_materials()
	load_products()

func on_load_edit_panel_by_materials():
	var compound_edit = load("res://Res/Prefabs/UI/CompoundEdit.tscn").instance()
	GameSetting.ai_panel.add_child(compound_edit)
	compound_edit.open_type = compound_edit._open_type.materials
	compound_edit.materials_info = materials_info
	compound_edit.products_info = products_info
	compound_edit.compound_panel = compound_panel
	compound_edit.init()

func on_load_edit_panel_by_products():
	var compound_edit = load("res://Res/Prefabs/UI/CompoundEdit.tscn").instance()
	GameSetting.ai_panel.add_child(compound_edit)
	compound_edit.open_type = compound_edit._open_type.products
	compound_edit.materials_info = materials_info
	compound_edit.products_info = products_info
	compound_edit.compound_panel = compound_panel
	compound_edit.init()

func distance_check(_node, _pos):
	if (_node.rect_global_position.distance_to(_pos) <=80):
		return true
	return false

func on_delete():
	CompoundWatermelonData.remove_a_piece_of_data(materials_info, products_info)
	compound_panel.emit_signal("_event_refresh")
