extends Node

enum _game_state{
	play,
	pause
}
var game_state = _game_state.play

func game_is_pause() ->bool:
	return game_state == _game_state.pause
func game_pause():
	game_state =_game_state.pause
func game_start():
	game_state =_game_state.play
	
var is_refresh_game = false

var is_first_enter = true
var is_close = false
var is_select_game = false

func set_select_game_flag(_flag):
	is_select_game = _flag

func set_game_state(_state):
	game_state = _state

#ui上面的运行按钮
var is_show_play_game_in_ai_words = false
#ui上面一键功能的图标
var is_show_tips_in_ai_words =false

#编辑模式
enum _editor_type{
	game,
	condition_words,
	condition_picture
}
var editor_type = _editor_type.game
var is_edtior_game = false
signal _event_save_obs
var selected_obj = null
func set_selected_obj(_node):
	selected_obj = _node
#var selected_obj_path = ""
#func set_load_obj_path(_path):
#	selected_obj_path = _path
var selected_obj_btn = null
func set_selected_obj_btn(_node):
	selected_obj_btn = _node

var selected_info_by_compound = null
func set_selected_info_by_compound(_node):
	selected_info_by_compound = _node
signal _event_touch_end

signal _event_use_prop
