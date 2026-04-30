extends Panel

var obs_path = "res://Src/prefabs/Obstacle/"
var texture_path
var type
var obs_type
var obs_name
var delete_btn
var add_btn
var content_btn
var custom_obs_info
var is_custom_obs

var is_add = false

var load_path = ""
var obj_modify_control
var char_load_path = "res://Src/prefabs/Gold/Gold_Letter.tscn"
var char_texture_path = "res://Src/images/Char/"
func set_char_pic(_path):
	var pic_name = _path
	var ascii = pic_name.to_ascii()[0]
	if (ascii >=97 && ascii <=122):
		pic_name = "_" +pic_name
	elif (ascii == 58):
		pic_name = "__1"
	elif (ascii == 42):
		pic_name = "__2"
	elif (ascii == 63):
		pic_name = "__3"
	return char_texture_path +pic_name +".png"

var picture_load_path = "res://Src/prefabs/Gold/Gold_Picture.tscn"

func init():
	content_btn = self.get_node("Button")
	delete_btn = self.get_node("Delete")

	if (is_add):
		content_btn.visible = false
		add_btn = self.get_node("Add")
		add_btn.connect("button_down", self, "on_add_content")
		add_btn.visible = true
		return
	content_btn.connect("button_down", self, "_on_button_down_click")
#	content_btn.connect("button_up", self, "_on_button_up_click")
	delete_btn.connect("button_down", self, "on_delete_content")
	
	if(GlobalSetting.editor_type == GlobalSetting._editor_type.game):
		content_btn.icon = ResourceManager.load(obs_name, texture_path)
		load_path = get_obs_load_path()
		if(is_custom_obs):
			delete_btn.visible = true
	elif (GlobalSetting.editor_type == GlobalSetting._editor_type.condition_words):
		content_btn.icon = ResourceManager.load(obs_name, set_char_pic(texture_path))
		load_path = char_load_path
	elif (GlobalSetting.editor_type == GlobalSetting._editor_type.condition_picture):
		content_btn.icon = ResourceManager.load(obs_name, texture_path)
		load_path = picture_load_path
	
	if (!obj_modify_control.is_connected("selected_other_content", self, "on_selected_other_content")):
		obj_modify_control.connect("selected_other_content", self, "on_selected_other_content")
func on_selected_other_content():
	self.get_node("Mask").visible = false

func on_add_content():
	GlobalSetting.set_selected_obj_btn(null)
	obj_modify_control.emit_signal("selected_other_content")
	AiHelper.connect("_event_texture_dispose_by_type", self, "on_texture_dispose", [], CONNECT_ONESHOT)
	AiHelper.open_phone_album(AI._change_type.object, custom_obs_info.get("Name"))

func on_texture_dispose(_change_type, _texture):
	add_btn.visible = false
	content_btn.visible = true
	obs_name = custom_obs_info["Name"]
	custom_obs_info["PicPath"] = FileUtility.serialized_texture(_texture)
	custom_obs_info["IsCreate"] = true
	GoldInfoManager.save_gold_info_by_id(custom_obs_info)
	texture_path = custom_obs_info["PicPath"]
	is_add = false
	is_custom_obs = true
	self.init()
	obj_modify_control.add_empty_content()

func _on_button_down_click():
	GameSetting.scene_obj_manager.is_button_down = false
	if (GlobalSetting.selected_obj_btn == null):
		GameSetting.camera.is_can_move = false
		GlobalSetting.set_selected_obj_btn(self)
		GlobalSetting.selected_obj_btn = self
		self.get_node("Mask").visible = true
	else:
		if(GlobalSetting.selected_obj_btn == self):
			GlobalSetting.set_selected_obj_btn(null)
			GameSetting.camera.is_can_move = true
			self.get_node("Mask").visible = false
		else:
			obj_modify_control.emit_signal("selected_other_content")
			GameSetting.camera.is_can_move = false
			GlobalSetting.set_selected_obj_btn(self)
			self.get_node("Mask").visible = true

func _on_button_up_click():
	pass

func on_delete_content():
	var tips = load("res://Src/prefabs/UI/ReconfirmTips.tscn").instance()
	GameSetting.canvas_layer.add_child(tips)
	tips.set_text("Are you sure you want to delete from the tool bar?")
	tips.connect("_event_reconform", self, "_on_reconform_delete", [], CONNECT_ONESHOT)
	obj_modify_control.emit_signal("selected_other_content")
	GlobalSetting.set_selected_obj_btn(null)
	GameSetting.camera.is_can_move = false

func _on_reconform_delete(_is_delete):
	if (_is_delete):
		custom_obs_info["IsCreate"] = false
		custom_obs_info["PicPath"] = ""
		GoldInfoManager.set_gold_info_by_id(custom_obs_info)
		self.get_node("Mask").visible = false
		self.visible = false
	GameSetting.camera.is_can_move = true

func get_obs_load_path():
	if (is_custom_obs):
		return "res://Src/prefabs/Obstacle/Obs_Custom.tscn"
	else:
		return obs_path +obs_name +".tscn"

func get_content_icon():
	return content_btn.icon

func call_deferred_add_child(_load_path):
	GlobalSetting.set_load_obj_path(_load_path)

func close():
	self._on_button_down_click()
	self.visible = false

