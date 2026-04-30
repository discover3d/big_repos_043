extends Panel

var ai_panel

var select_condition_panel
var select_words_btn
var select_picture_btn

var words_panel
var coditon_input
var coditon_label

var picture_panel

var confirm_btn

var gold_son_scripts
func _ready():
	ai_panel = self.get_parent()
	
	select_condition_panel = self.get_node("NinePatchRect/SelectConditionPanel")
	select_words_btn = select_condition_panel.get_node("Words")
	select_words_btn.connect("button_down", self, "on_select_words")
	select_picture_btn = select_condition_panel.get_node("Pictures")
	select_picture_btn.connect("button_down", self, "on_picture_words")
	
	words_panel = self.get_node("NinePatchRect/WordsPanel")
	coditon_input = words_panel.get_node("Panel/CoditonInput")
	coditon_label = words_panel.get_node("Panel/CoditonInput/Label")
	coditon_input.connect("focus_entered", self, "on_coditon_focus_entered")
	coditon_input.connect("focus_exited", self, "on_coditon_focus_exited")
	
	picture_panel = self.get_node("NinePatchRect/PicturePanel")
	
	confirm_btn = self.get_node("NinePatchRect/Button")
	confirm_btn.connect("button_down", self, "on_close_self")
	
	gold_son_scripts = preload("res://Src/Scripts/Gold/Gold_Son.gd")
	
	record_pos_y = rect_position.y
	record_button_pos_y = confirm_btn.rect_position.y

func init():
	words_panel.visible = false
	picture_panel.visible = false
	confirm_btn.visible = false
	select_condition_panel.visible = true

func on_select_words():
	select_condition_panel.visible = false
	words_panel.visible = true
	confirm_btn.visible = true
	GlobalSetting.editor_type = GlobalSetting._editor_type.condition_words
	refresh_words()
	
func on_picture_words():
	select_condition_panel.visible = false
	picture_panel.visible = true
	picture_panel.init()
	confirm_btn.visible = true
	GlobalSetting.editor_type = GlobalSetting._editor_type.condition_picture
	

func refresh_words():
	coditon_label.text = GameManager.game_key

func on_close_self():
	GameManager.set_key_enable(true)
	self.visible = false
	GlobalSetting.is_edtior_game = true
	if (GlobalSetting.editor_type == GlobalSetting._editor_type.condition_words):
		GameManager.set_key_type(GameManager._key_type.words)
	elif (GlobalSetting.editor_type == GlobalSetting._editor_type.condition_picture):
		GameManager.set_key_type(GameManager._key_type.picture)
	SceneManager.scene_skip("res://Scenes/Default_Game.tscn", SceneManager._current_game_state.game)

var is_pop_keybord_already
var is_pop_keybord
func _process(delta):
	if (is_pop_keybord):
		if (OS.get_virtual_keyboard_height() >0): return
		is_pop_keybord = false
		if (SceneManager.current_game_state == SceneManager._current_game_state.game):
			self.rect_position.y =record_pos_y
			confirm_btn.rect_position.y =record_button_pos_y
	if (is_pop_keybord_already):
		if (OS.get_virtual_keyboard_height() >0):
			is_pop_keybord_already = false
			is_pop_keybord = true

func on_coditon_focus_entered():
	if (SceneManager.current_game_state == SceneManager._current_game_state.game):
		self.rect_position.y =-150
		confirm_btn.rect_position.y =200
		is_pop_keybord_already = true
	coditon_input.text = coditon_label.text
	coditon_label.text = ""
var record_pos_y
var record_button_pos_y
func on_coditon_focus_exited():
	coditon_label.text = coditon_input.text
	#清理之前的数据
	var path =TableManager.get_user_path_by_name("user_condition_words")
	FileUtility.write_file_by_json(path, JSON.print([]))
	GameManager.set_game_key(coditon_label.text)
	
	coditon_input.text = ""

