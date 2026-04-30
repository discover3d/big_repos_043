extends Node

var picture_panel

var info

var add_btn
var delete_btn
var texture_rect

func init():
	add_btn = self.get_node("Add")
	if (!add_btn.is_connected("button_down", self, "on_add_pic")):
		add_btn.connect("button_down", self, "on_add_pic")
	delete_btn = self.get_node("Delete")
	if (!delete_btn.is_connected("button_down", self, "on_delete_pic")):
		delete_btn.connect("button_down", self, "on_delete_pic")
	texture_rect = self.get_node("TextureRect")
	if (info == null):
		add_btn.visible = true
		delete_btn.visible = false
		texture_rect.visible = false
	else:
		texture_rect.texture = ResourceManager.load(info.get("key"), info.get("pic_path"))
		texture_rect.visible = true
		delete_btn.visible = true
		add_btn.visible = false

func on_add_pic():
	PluginManager.open_gallery()
	AiHelper.connect("_event_texture_dispose_by_type", self, "on_texture_dispose")
	if (info == null):
		info = {}
	info["key"] = GameManager.generate_pic_key()
	AiHelper.open_phone_album(AI._change_type.object, info.get("key"))
func on_delete_pic():
	var tips = load("res://Src/prefabs/UI/ReconfirmTips.tscn").instance()
	GameManager.ai_panel.add_child(tips)
	tips.set_text("Are you sure you want to delete from the tool bar?")
	tips.connect("_event_reconform", self, "_on_reconform_delete", [], CONNECT_ONESHOT)
func _on_reconform_delete(_is_delete):
	if (_is_delete):
		GameManager.remove_condition_pic_info(info.get("key"))
		self.info = null
		self.visible = false

func on_texture_dispose(_type, _texture):
	AiHelper.disconnect("_event_texture_dispose_by_type", self, "on_texture_dispose")
	info["pic_path"] = FileUtility.serialized_texture(_texture)
	info["is_generate_in_scene"] = false
	texture_rect.texture = _texture
	texture_rect.visible = true
	add_btn.visible = false
	delete_btn.visible = true
	picture_panel.add_empty_content()
	GameManager.add_condition_pic_info(info)



