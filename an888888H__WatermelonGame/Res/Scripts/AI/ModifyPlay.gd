extends VBoxContainer

var playbtn
var changebtn

var bg4
var change_hint

var is_refresh_help_text = false
func _ready():
	playbtn = self.get_node("NinePatchRect3/Play")
	playbtn.connect("button_down", self, "_on_play")
	changebtn = self.get_node("NinePatchRect3/Change")
	changebtn.connect("button_down", self, "_on_change")
	change_hint = self.get_node("Hint")
	bg4 = change_hint.get_node("NinePatchRect3/bg4")
	if (is_refresh_help_text):
		refresh_help_text()
	else:
		refresh_default_help_text()
func refresh_default_help_text():
	for k in bg4.get_children():
		k.show_label = ""
		k.is_can_btn = true
		k.init()
func refresh_help_text():
	var help_text_count = TableManager.help_info.size()
	var unique_numbers = []
	var total_numbers = 5
	while (unique_numbers.size() < total_numbers):
		var random_number = randi() % help_text_count
		if (unique_numbers.find(random_number) == -1):
			unique_numbers.append(random_number)
	var index = 0
	var is_change_title = false
	var not_can_btn_hint_list = []  #不能进行点击的提示列表
	var is_has_can_btn_hint = false
	for k in bg4.get_children():  #可以进行点击的提示列表
		#字典里只有一对键值对 先这么写了
		var tips_info =TableManager.help_info[unique_numbers[index]]
		var is_can_btn = tips_info.values()[0]
		index +=1
		if (is_can_btn):
			var message = tips_info.keys()[0]
			k.show_label = message
			k.is_can_btn = true
			k.init()
			is_has_can_btn_hint = true
		else:
			k.visible = false
			not_can_btn_hint_list.append(tips_info)
			continue
	if (!is_has_can_btn_hint):
		self.get_node("Hint/NinePatchRect3").visible = false
			
	var nine_patch_4_bg_4 = self.get_node("Hint/NinePatchRect4/bg4")
	if (not_can_btn_hint_list.size() >0):
		self.get_node("Hint/NinePatchRect4").visible = true
		index = 0
		var nine_patch_4_bg_4_children = nine_patch_4_bg_4.get_children()
		for k in not_can_btn_hint_list: #不可以进行点击的提示列表
			var child = nine_patch_4_bg_4_children[index]
			child.visible = true
			child.is_can_btn = false
			child.show_label = k.keys()[0]
			child.init()
			index +=1

	call_deferred("refresh_hint_nine_patch_rect_high")
#	refresh_hint_nine_patch_rect_high()

func _on_play():
	SceneManager.scene_skip("res://Scenes/GameScene.tscn", SceneManager._current_game_state.game)
	
func _on_change():
	change_hint.visible = true
	refresh_default_help_text()

func refresh_hint_nine_patch_rect_high():
	var nine_patch_rect3 = self.get_node("Hint/NinePatchRect3")
	var nine_patch_rect4 = self.get_node("Hint/NinePatchRect4")
	if (nine_patch_rect3.visible == true):
		refresh_nine_path_high(nine_patch_rect3)
	if (nine_patch_rect4.visible == true):
		refresh_nine_path_high(nine_patch_rect4)

func refresh_nine_path_high(_nine_patch):
	var label = _nine_patch.get_node("Label")
	var box_container = _nine_patch.get_node("bg4")
	_nine_patch.rect_min_size.y =label.rect_size.y +box_container.rect_size.y +100

