extends Panel

var open_btn
var close_btn
#var add_height = 55

var win_txt_container
var win_txt_son

var char_texture_path = "res://Src/images/Char/"

func _ready():
	pass
	
func init():
	open_btn = self.get_node("Open")
	open_btn.connect("button_down", self, "on_open_btn_down")
	close_btn = self.get_node("Close")
	close_btn.connect("button_down", self, "on_close_btn_down")
	open_btn.connect("button_up", self, "on_btn_up")
	close_btn.connect("button_up", self, "on_btn_up")
	win_txt_container = self.get_node("WinTxt")
	win_txt_son = win_txt_container.get_node("Panel")

	if(GameManager.key_type == GameManager._key_type.words):
		refresh_txt_show()
		self.get_node("Label2").text = "Collect Letters"
	elif (GameManager.key_type == GameManager._key_type.picture):
		refresh_txt_show_by_picture()
		self.get_node("Label2").text = "Collect Images"
	call_deferred("refresh_height")

func on_open_btn_down():
	call_deferred("call_deferred_btn_down", true)
	refresh_text_image_show(false)
	GameSetting.set_selected_ui(true)
func on_close_btn_down():
	call_deferred("call_deferred_btn_down", false)
	refresh_text_image_show(true)
	GameSetting.set_selected_ui(true)
func on_btn_up():
	GameSetting.set_selected_ui(false)
func call_deferred_btn_down(_bool):
	open_btn.visible = !_bool
	close_btn.visible = _bool
#刷新文字下面对应图标显示
func refresh_text_image_show(_visible):
	var win_txt_container_children = win_txt_container.get_children()
	for k in win_txt_container_children:
		k.get_node("Icon").visible = _visible

func refresh_txt_show():
	var key_list_count = GameManager.game_key_list.size()
	var children_count = win_txt_container.get_child_count()
	var differ = key_list_count -children_count
	#如果当前子物体的数量不够显示  就增加
	if (differ >0):
		for k in differ:
			var new_son =win_txt_son.duplicate()
			win_txt_container.add_child(new_son)
	var index = 0
	for k in GameManager.game_key_list:
		var son = win_txt_container.get_child(index)
		son.get_node("Label").text = k
		if (index == 0):
			son.get_node("Tips").visible = true
		index +=1
		
		#拼接图片的路径
		var pic_name = k
		var ascii = k.to_ascii()[0]
		if (ascii >=97 && ascii <=122):
			pic_name = "_" +k
		elif (ascii == 58):
			pic_name = "__1"
		elif (ascii == 42):
			pic_name = "__2"
		elif (ascii == 63):
			pic_name = "__3"
		var pic_path = char_texture_path +pic_name +".png"
		son.get_node("Char").texture = ResourceLoader.load(pic_path)
		son.visible = true

func refresh_txt_show_by_picture():
	var key_list_count = GameManager.user_condition_pic_info.size()
	var children_count = win_txt_container.get_child_count()
	var differ = key_list_count -children_count
	#如果当前子物体的数量不够显示  就增加
	if (differ >0):
		for k in differ:
			var new_son =win_txt_son.duplicate()
			win_txt_container.add_child(new_son)
	var index = 0
	for k in GameManager.user_condition_pic_info:
		var son = win_txt_container.get_child(index)
#		son.get_node("Label").text = k
		if (index == 0):
			son.get_node("Tips").visible = true
		index +=1
		var pic = ResourceManager.load(k.get("key"), k.get("pic_path"))
		son.get_node("Char").texture = pic
		son.visible = true

func refresh_height():
	self.rect_size.y += win_txt_container.rect_size.y -60

func refresh_key_index():
	if (GameManager.current_disestion_index >= win_txt_container.get_child_count()): return
	win_txt_container.get_child(GameManager.current_disestion_index -1).get_node("Tips").visible = false
	win_txt_container.get_child(GameManager.current_disestion_index).get_node("Tips").visible = true

func reset_txt_color():
	var win_txt_container_children = win_txt_container.get_children()
	for k in win_txt_container_children:
		k.get_node("Label").self_modulate = Color.white







