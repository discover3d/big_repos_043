extends Panel

var add_content
var scroll_container
var hbox_container
var target

func _ready():
	scroll_container = self.get_node("ScrollContainer")
	scroll_container.connect("gui_input", self, "on_gui_input")
	var h_scrollbar = scroll_container.get_h_scrollbar()
	h_scrollbar.connect("gui_input", self ,"on_gui_input")
	hbox_container = self.get_node("ScrollContainer/HBoxContainer")
	add_content = hbox_container.get_node("AddContent")
	
	if (GlobalSetting.is_edtior_game):
		if (GlobalSetting.editor_type == GlobalSetting._editor_type.game):
			obs_edit()
		elif (GlobalSetting.editor_type == GlobalSetting._editor_type.condition_words):
			GameSetting.condition_words_obj_manager.connect("_event_residue_key_in_edit", self, "on_generate_residue_key")
		elif (GlobalSetting.editor_type == GlobalSetting._editor_type.condition_picture):
			GameSetting.condition_pic_obj_manager.connect("_event_residue_key_pic_in_edit", self, "on_generate_residue_key_pic")
	else:
		self.visible = false

#移动下拉条时让摄像机停止移动
func on_gui_input(_event):
	if (_event.is_action_pressed("touch")):
		GameSetting.camera.is_can_move = false
	elif (_event.is_action_released("touch")):
		GameSetting.camera.is_can_move = true

func obs_edit():
	obs_refresh()
	load_top_tips()
func on_generate_residue_key(_key_list):
	words_edit(_key_list)
func words_edit(_key_list):
	words_refresh(_key_list)
	load_top_tips()
func on_generate_residue_key_pic(_pic_list):
	picture_edit(_pic_list)
func picture_edit(_pic_list):
	picture_refresh(_pic_list)
	load_top_tips()

var tips
func load_top_tips():
	if (tips == null):
		tips = load("res://Src/prefabs/UI/EditEnterTip.tscn").instance()
		call_deferred("call_set_parent", GameSetting.canvas_layer, tips)

func call_set_parent(_parent, _node):
	_parent.add_child(_node)
	_parent.move_child(_node, 0)

func obs_refresh():
	load_obs_content()
signal selected_other_content
func load_obs_content():
	var obs_info = GoldInfoManager.get_all_obs_info()
	var obs_info_size = obs_info.size()
	var child_count = hbox_container.get_child_count()
	var max_number = max(obs_info_size, child_count)
	for k in max_number:
		if (!obs_info[k].IsCreate): continue
		var content
		if (k >= obs_info_size):
			hbox_container.get_child(k).visible = false
			continue
		elif (k >= child_count):
			content = add_content.duplicate()
			hbox_container.add_child(content)
		else:
			content = hbox_container.get_child(k)
		content.visible = true
		content.texture_path = obs_info[k]["PicPath"]
		content.type = obs_info[k]["Type"]
		content.obs_type = obs_info[k]["ObsType"]
		content.obs_name = obs_info[k]["Name"]
		if (!obs_info[k]["IsDefault"]):
			content.is_custom_obs = true
			content.custom_obs_info = obs_info[k]
		content.obj_modify_control = self
		content.init()
	add_empty_content()

func add_empty_content():
	var obs_info = GoldInfoManager.get_all_obs_info()
	var obs_info_size = GoldInfoManager.get_can_generate_obs_count()
	var is_generate_empty_content = obs_info_size< GoldInfoManager.max_obs_count
	if (is_generate_empty_content):
		var content = add_content.duplicate()
		hbox_container.add_child(content)
		content.custom_obs_info = obs_info[obs_info_size]
		content.is_add = true
		content.obj_modify_control = self
		content.init()

func words_refresh(_key_list):
	load_words_content(_key_list)
func load_words_content(_key_list):
	var words_info = _key_list
	var words_info_size = _key_list.size()
	var child_count = hbox_container.get_child_count()
	var max_number = max(words_info_size, child_count)
	for k in max_number:
		var content
		if (k >= words_info_size):
			hbox_container.get_child(k).visible = false
			continue
		elif (k >= child_count):
			content = add_content.duplicate()
			hbox_container.add_child(content)
		else:
			content = hbox_container.get_child(k)

		content.visible = true
		content.texture_path = words_info[k]
#		content.type = obs_info[k]["Type"]
#		content.obs_type = obs_info[k]["ObsType"]
		content.obs_name = words_info[k]
		content.obj_modify_control = self
		content.init()

func picture_refresh(_pic_list):
	load_picture_content(_pic_list)
func load_picture_content(_pic_list):
	var picture_info = _pic_list
	var picture_info_size = _pic_list.size()
	var child_count = hbox_container.get_child_count()
	var max_number = max(picture_info_size, child_count)
	for k in max_number:
		var content
		if (k >= picture_info_size):
			hbox_container.get_child(k).visible = false
			continue
		elif (k >= child_count):
			content = add_content.duplicate()
			hbox_container.add_child(content)
		else:
			content = hbox_container.get_child(k)

		content.visible = true
		content.texture_path = picture_info[k].get("pic_path")
		content.obs_name = picture_info[k].get("key")
		content.obj_modify_control = self
		content.init()
