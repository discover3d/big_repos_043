extends VBoxContainer

var select_img_btn

var select_pic_panel
var is_modify_obj_pic = false

var select_type
var show_text
var select_music_btn

func _ready():
	select_img_btn = get_node("NinePatchRect2/bg4/bg3/Button")
	select_img_btn.connect("button_down", self, "_on_select_img")
	select_music_btn = get_node("NinePatchRect2/bg4/bg4/Button")
	select_music_btn.connect("button_down", self, "_on_select_img")
	
	show_text = self.get_node("NinePatchRect2/Label")
	
	if(SceneManager.current_game_state == SceneManager._current_game_state.ui):
		select_pic_panel = self.get_tree().get_root().get_node("Control/Panel/SelectPicPanel")
	elif (SceneManager.current_game_state == SceneManager._current_game_state.game):
		select_pic_panel = self.get_tree().get_root().get_node("Node2D/TalkWindow/SelectPicPanel")
	
func refresh(_type):
	if (_type == AI._change_type.default):
		show_text.text = "Please upload or select an image to create."
	elif (_type == AI._change_type.bird):
		show_text.text = "Please select a picture."
	elif (_type == AI._change_type.pig):
		show_text.text = "Please select a picture."
	elif (_type == AI._change_type.bg):
		show_text.text = "Please select a picture."
	elif (_type == AI._change_type.bg_music):
		select_music_btn.get_parent().visible = true
		select_img_btn.get_parent().visible = false
		show_text.text = "Please select a music."
	
func _on_select_img():
	select_pic_panel.is_modify_obj_pic = is_modify_obj_pic
	funcref(select_pic_panel, "_visible_switch").call_func(true, select_type)



