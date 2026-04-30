extends Panel

var select_p_p_selectedbtn1
var select_p_p_selectedbtn2
var select_p_p_closebtn
var grid_container

var ai_panel

var album_panel
var music_panel

var path_pic = "res://Res/Images/Pic/"
var path_bg = "res://Res/Images/Bg/"
var path_bg_music = "res://Res/Music/"

var gold_path = ""
var node = null
func set_path(_path, _node):
	gold_path = _path
	node = _node

var all_pic_name = []
var all_bg_name = []
var all_bg_music_name = []
var all_bird_name = []
var all_pig_name = []
var all_house_type_name = []

var select_btn_tt

var is_modify_obj_pic = false

func _ready():
	select_btn_tt = self.get_node("Panel/GridContainer/VBoxContainer/T1")
	
	grid_container = self.get_node("Panel/GridContainer")
	
	album_panel = self.get_node("Head/TextureRect")
	music_panel = self.get_node("Head/TextureRect2")
	
	select_p_p_closebtn = self.get_node("Head/Return")
	select_p_p_closebtn.connect("button_down", self, "_on_close_select_pic_panel")
	
	ai_panel = GameSetting.ai_panel
#	if(SceneManager.current_game_state == SceneManager._current_game_state.ui):
#		ai_panel = self.get_tree().get_root().get_node("Control/Panel/AIPanel")
#	elif (SceneManager.current_game_state == SceneManager._current_game_state.game):
#		ai_panel = self.get_tree().get_root().get_node("Node2D/CanvasLayer/TalkWindow/AIPanel")
	
	all_bg_name = FileUtility.get_file_name_by_path(path_bg, "png", null)
	all_bg_music_name = FileUtility.get_file_name_by_path(path_bg_music, "mp3", null)
	all_pic_name = FileUtility.get_file_name_by_path(path_pic, "png", null)
	all_pic_name.sort_custom(self, "sort_filenames_numeric")

func sort_filenames_numeric(a, b):
	var pattern = "^pic_(\\d+)\\.png$"
	var regex = RegEx.new()
	regex.compile(pattern)
	var result_a = regex.search(a)
	var result_b = regex.search(b)
	
	if (result_a and result_b):
		var num_a = int(result_a.get_string(1))
		var num_b = int(result_b.get_string(1))
		return num_a <num_b
	else:
		return a <b

func _on_close_select_pic_panel():
	_visible_switch(false)
	is_modify_obj_pic = false

func _visible_switch(_visible :bool, _select_type = AI._change_type.default):
	self.visible = _visible
	if (_visible == false): return
	
	if (_select_type == AI._change_type.default):
		album_panel.visible = true
	if (_select_type == AI._change_type.bg):
		album_panel.visible = true
	elif (_select_type == AI._change_type.bg_music):
		music_panel.visible = true
		album_panel.visible = false
	elif (_select_type == AI._change_type.path):
		music_panel.visible = true
		
	load_select_btn(_select_type)

var is_load_null_btn = false
func load_select_btn(_type):
	is_load_null_btn = false
	var path = ""
	var arr
	if (_type == AI._change_type.default):
		arr = all_pic_name
		path = path_pic
	if (_type == AI._change_type.bg):
		arr = all_bg_name
		path = path_bg
	elif (_type == AI._change_type.bg_music):
		arr = all_bg_music_name
		path = path_bg_music
		is_load_null_btn = true
	elif (_type == AI._change_type.path):
		path = gold_path
		arr = FileUtility.get_file_name_by_path(gold_path, "png", null)
	var child_count = grid_container.get_node("VBoxContainer").get_child_count()
	var max_count = max(child_count, arr.size())
	var limit_btn_click_count = 1
	for k in max_count:
		var tt
		var btn
		var bg
		if (k >= arr.size()):
			grid_container.get_node("VBoxContainer").get_child(k).visible = false
			continue
		elif (k >= child_count):
			tt = select_btn_tt.duplicate()
			grid_container.get_node("VBoxContainer").add_child(tt)
		else:
			tt = grid_container.get_node("VBoxContainer").get_child(k)
		
		tt.visible = true
		btn = tt.get_node("Btn")
		bg = tt.get_node("bg")
		var new_path = ""
		new_path = path +arr[k]
		if (_type == AI._change_type.bg_music):
			new_path = path +"pic.png"
		bg.texture = ResourceLoader.load(new_path)
		if (btn.is_connected("button_down", btn, "_on_selected_button")):
			btn.disconnect("button_down", btn, "_on_selected_button")
		if (_type == AI._change_type.default):  #相册图片只有第一张可以用
			if (k <limit_btn_click_count):
				btn.connect("button_down", btn, "_on_selected_button")
		else:
			btn.connect("button_down", btn, "_on_selected_button")
			
		btn.res_path = new_path
		btn.res_name = arr[k]
		btn.change_type = _type
		btn.select_pic_panel = self
		if (_type == AI._change_type.bg_music):
			tt.get_node("Name").visible = true
			tt.get_node("Name").text = arr[k].substr(0, arr[k].length() - 4)
		else:
			tt.get_node("Name").visible = false
	if (is_load_null_btn):
		load_null_pic(_type, path)
func load_null_pic(_type, _path):
	var tt
	var btn
	var bg
	tt = select_btn_tt.duplicate()
	grid_container.get_node("VBoxContainer").add_child(tt)
	tt.visible = true
	btn = tt.get_node("Btn")
	bg = tt.get_node("bg")
	var new_path = ""
	if (_type == AI._change_type.bg_music):
		new_path = _path +"null.png"
	bg.texture = ResourceLoader.load(new_path)
	if (btn.is_connected("button_down", btn, "_on_selected_button")):
		btn.disconnect("button_down", btn, "_on_selected_button")
	btn.connect("button_down", btn, "_on_selected_button")
	btn.change_type = _type
	btn.select_pic_panel = self
	if (_type == AI._change_type.bg_music):
		tt.get_node("Name").visible = true
		tt.get_node("Name").text = "No music"
	else:
		tt.get_node("Name").visible = false
	grid_container.get_node("VBoxContainer").move_child(tt, 0)

func show_conversation(_res_path, _res_name, _change_type):
	if (is_modify_obj_pic):
		var data
		var ai_return_message
		if (_change_type == AI._change_type.path):
			node.set_path(_res_path)
		else:
			data["图片素材"] = _res_name
	#		BirdSetting.replace_config_data(data)
			print(data)
	#		GlobalSetting.is_show_play_game_in_ai_words = true
			funcref(ai_panel, "_generate_ai_message").call_func(ai_return_message)
	else:
		if (_res_path == ""):
			select_null_dispose(_change_type)
		else:
			select_dispose(_res_path, _res_name, _change_type)
			var input_img = load("res://Res/Prefabs/AI/InputImg.tscn").instance()
			var texture = ResourceLoader.load(_res_path)
			input_img.get_node("NinePatchRect/SelectedImg").texture = texture
			funcref(ai_panel, "_add_talk_content").call_func(input_img)
		if (_change_type == AI._change_type.bg_music):
			ai_panel.game_of_searching(false)
		else:
			ai_panel.game_of_searching(true)

	_on_close_select_pic_panel()

func get_new_pic_name_by_name(_name, _change_type) ->String:
	return ""

func select_dispose(_res_path, _res_name, _change_type):
	if (_change_type == AI._change_type.default):
		pass
	elif (_change_type == AI._change_type.bg):
		GameSetting.set_bg(_res_path)
	elif (_change_type == AI._change_type.bg_music):
		GameSetting.set_bg_music(path_bg_music +_res_name)
func select_null_dispose(_change_type):
	if (_change_type == AI._change_type.default):
		pass
	elif (_change_type == AI._change_type.bg):
		GameSetting.set_bg("")
	elif (_change_type == AI._change_type.bg_music):
		GameSetting.set_bg_music("")





