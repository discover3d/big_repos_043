extends Node

enum _change_type{
	default = 0,
	bg = 1,
	bg_music,
	path,  #用来返回路径
	object  #对象  蛇 or道具 or障碍物
}

var change_type = _change_type.default

signal _event_send_message
func send_message(_message):
	emit_signal("_event_send_message", _message)
signal _event_send_message_from_ai
func send_message_from_ai(_message, _is_rich = false):
	emit_signal("_event_send_message_from_ai", _message, _is_rich)

# 放所有操作的table
var file_path_operation_set = "res://Res/Table/OperationSet.json"
var operation_set :Dictionary

func _ready():
	randomize()
	operation_set = FileUtility.read_file_json_of_dic(file_path_operation_set)
	
func get_number_in_string(_str :String) ->int:
	var data = _str.split(" ")
	var regex = RegEx.new()
	var return_number = -1
	regex.compile("\\d+")
	for d in data:
		var match_number = regex.search(d)
		
		if match_number != null:
			return_number = match_number.get_string().to_int()
			
	return return_number

var ai_dialogue_return = ""
func match_operation(_instruct) ->String:
	var operation_set_new = {}
	var ai_return_dic = {}
	operation_set_new = operation_set
	var key = null
	var val
	for i in _instruct:
		# 如果是字典 就说明里面包含操作
		if(typeof(i) == TYPE_DICTIONARY):
			if (len(i) == 0):
				break
			
			key = i.keys()[0]
			val = i.get(key)
			if(typeof(val) == TYPE_STRING):
				if (val == "new"):continue

			ai_return_dic = i
			if (operation_set_new.get(key) == null):
				break

			operation_set_new = operation_set_new[key]
			break
		if (operation_set_new.get(i) == null):
			print("返回的结果跟指令不匹配")
			return "Sorry, what you want to do might be ‘{0}’, but we do not support it yet.".format([GameSetting.ai_http.desc])
		operation_set_new = operation_set_new[i]
		
	var func_name = operation_set_new.keys()[0] 
	if (func_name == ""):
		print("指令暂时没有")
		return "Sorry, what you want to do might be ‘{0}’, but we do not support it yet.".format([GameSetting.ai_http.desc])
	var func_return
	if (key == null):
		func_return = funcref(self, func_name).call_func()
	else:
		func_return = funcref(self, func_name).call_func(ai_return_dic)

	if (func_return != null and func_return != ""):
		return func_return
	var return_message
	if (ai_dialogue_return != ""):
		return_message = ai_dialogue_return
		ai_dialogue_return = ""
	else:
		return_message = operation_set_new.values()[0]
	return return_message

#bg
func background_operation(_args):
	if (_args == "music"):
		chang_music()
	elif (_args == "picture"):
		chang_background()
func chang_background():
	AiHelper.open_phone_album(_change_type.bg, "bg")
func chang_music():
	AiHelper.open_file_manager()
func mute_music():
	GameSetting.set_bg_music_enable(false)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("The background music has been muted.")
func enable_music():
	GameSetting.set_bg_music_enable(true)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("The background music has been turned on.")

func enter_edit_mode(_args = null):
	GlobalSetting.editor_type = GlobalSetting._editor_type.game
	GlobalSetting.is_edtior_game = true
	SceneManager.scene_skip("res://Scenes/Default_Game.tscn", SceneManager._current_game_state.game)
	
#timer
func operation_game_timer(_func_name, _dic):
	funcref(self, _func_name).call_func(_dic)
func open_game_timer():
	GameSetting.set_game_timer_endable(true)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("The game timer is on.")
func close_game_timer():
	GameSetting.set_game_timer_endable(false)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("The game timer is off.")
func set_game_timer(_dic):
	var args = _dic.get("args")
	GameSetting.set_countdown_time(args)
	GameSetting.set_game_timer_endable(true)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("The game timing setting was successful.")
func increase_game_timer(_args = {"args": 30}):
	var args = _args.get("args")
	GameSetting.increase_countdown_time(args)
	GameSetting.set_game_timer_endable(true)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("The game timing setting was successful.")
func decrease_game_timer(_args = {"args": 30}):
	var args = _args.get("args")
	GameSetting.increase_countdown_time(-args)
	GameSetting.set_game_timer_endable(true)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("The game timing setting was successful.")


# help
func open_help_panel():
	AiHelper.open_help_panel()

# reset game
func reset_game():
	var confirm_tips = AiHelper.load_edit_confirm_tips()
	confirm_tips.set_text("Are you sure to reset the game?")
	confirm_tips.connect("_event_default", self, "on_reset_game_default", [], CONNECT_ONESHOT)
func on_reset_game_default(_is_default):
	if (_is_default):
		TableManager.update_data()
		ResourceManager.remove_cache()
		GameSetting.emit_signal("_event_refresh_data")
		GlobalSetting.is_show_play_game_in_ai_words = true
		send_message_from_ai("The game has been reset.")
	else:
		send_message_from_ai("Cancel reset.")

#list
func open_fruit_list():
	AiHelper.open_fruit_list()
func open_prop_list():
	AiHelper.open_prop_list()
func open_compound_list():
	AiHelper.open_compound_list()
func open_mode_list():
	AiHelper.open_mode_list()
func open_weight_list(_arga = {"args": ""}):
	AiHelper.open_weight_list()

#mode
func set_game_mode(_args = {"args" : "basic"}):
	if (_error_check(_args, "args")): return
	var args = _args.get("args")
	if (args == "basic"):
		GameSetting.set_game_mode(GameSetting._game_mode.basic)
		GlobalSetting.is_show_play_game_in_ai_words = true
		send_message_from_ai("Set the game mode to the base")
	elif (args == "enhanced"):
		GameSetting.set_game_mode(GameSetting._game_mode.advanced)
		GlobalSetting.is_show_play_game_in_ai_words = true
		send_message_from_ai("Set the game mode to the enhanced")
	elif (args == "advanced"):
		GameSetting.set_game_mode(GameSetting._game_mode.expert)
		GlobalSetting.is_show_play_game_in_ai_words = true
		send_message_from_ai("Set the game mode to the advanced")

#pool
func increase_fruit_pool(_args):
	pass
func decrease_fruit_pool(_args):
	pass

#odd
const def_odds_val = 10
func increase_fruit_odd(_args):
	var modify_name = _args.get("args")
	WatermelonData.change_watermelon_weight_by_name(modify_name, def_odds_val)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("increases the probability of item {0} appearing".format([modify_name]))
func decrease_fruit_odd(_args):
	if(_error_check(_args, "fruit")): return
	var modify_name = _args.get("args")
	WatermelonData.change_watermelon_weight_by_name(modify_name, -def_odds_val)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("decrease the probability of item {0} appearing".format([modify_name]))
func increase_bomb_odd():
	PropData.change_prop_weight_by_name("Bomb")
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("increases the probability of item bomb appearing")
func set_fruit_odd(_args):
	if(_error_check(_args, "fruit")): return
	var fruit = _args.get("fruit")
	if(_error_check(_args, "args")): return
	var args = _args.get("args")
	WatermelonData.set_watermelon_weight_by_name(fruit, args *100)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("The probability of successfully modifying object {0}".format([fruit]))
func set_bomb_odd(_args):
	if(_error_check(_args, "args")): return
	var args = _args.get("args")
	PropData.set_prop_weight_by_name("Bomb", args *100)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("The probability of successfully modifying bomb")
func set_swap_card_odd(_args):
	if(_error_check(_args, "args")): return
	var args = _args.get("args")
	PropData.set_prop_weight_by_name("Swap Card", args *100)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("The probability of successfully modifying swap card")
func set_freeze_odd(_args):
	if(_error_check(_args, "args")): return
	var args = _args.get("args")
	PropData.set_prop_weight_by_name("Freeze", args *100)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("The probability of successfully modifying freeze")
func set_lightning_odd(_args):
	if(_error_check(_args, "args")): return
	var args = _args.get("args")
	PropData.set_prop_weight_by_name("Lightning", args *100)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("The probability of successfully modifying lightning")

#size
func increase_fruit_size(_args):
	if(_error_check(_args, "fruit")): return
	var fruit = _args.get("fruit")
	if(_error_check(_args, "args")): return
	var args = _args.get("args")
	if(args == null): args = 1.5
	WatermelonData.change_watermelon_size_by_name(fruit, args)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Object {0} is enlarged".format([fruit]))
func decrease_fruit_size(_args):
	if(_error_check(_args, "fruit")): return
	var fruit = _args.get("fruit")
	if(_error_check(_args, "args")): return
	var args = _args.get("args")
	if(args == null): args = 0.5
	WatermelonData.change_watermelon_size_by_name(fruit, args)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Object {0} is shrunk".format([fruit]))
func set_fruit_size(_args):
	if(_error_check(_args, "fruit")): return
	var fruit = _args.get("fruit")
	if(_error_check(_args, "args")): return
	var args = _args.get("args")
	WatermelonData.change_watermelon_size_by_name(fruit, args)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Object {0} size changed successfully".format([fruit]))


#death line"
func increase_death_line():
	GameSetting.increase_death_line()
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("raise the death line")
func decrease_death_line():
	GameSetting.decrease_death_line()
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("reduce the death line")

#winning condition
func open_winning_condition():
	GameSetting.enable_winning_condition(true)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Game victory condition has been enable.")
func close_winning_condition():
	GameSetting.enable_winning_condition(false)
	GameSetting.set_game_timer_endable(false)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Game victory condition has been disable.")
func set_winning_condition():
	GameSetting.enable_winning_condition(true)
	AiHelper.open_target_score_panel()

#skin
#func set_
func change_skin(_args = {"args" :"fruit"}):
	var args = _args.get("args")
	if (args == "prop"):
		AiHelper.open_prop_list()
	elif (args == "fruit"):
		AiHelper.open_fruit_list()
	elif (args == "bomb"):
		AiHelper.open_score_panel_by_prop("Bomb")
	elif (args == "Swap Card"):
		AiHelper.open_score_panel_by_prop("Swap Card")
	elif (args == "Lightning"):
		AiHelper.open_score_panel_by_prop("Lightning")
	elif (args == "Freeze"):
		AiHelper.open_score_panel_by_prop("Freeze")

#drop
func change_drop_count(_args):
	var args = _args.get("args")
	GameSetting.set_drop_count(args)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Number of drops changed to {0}".format([str(args)]))
func disable_drop_more_object(_args = {"args": "fruit"}):
	var args = _args.get("args")
	GameSetting.set_drop_count(1)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Number of drops changed to 1")

#add
func add_obj_in_refresh_pool(_args = {"args": "A"}):
	var args = _args.get("args")
	var fruit_info = WatermelonData.get_info_by_name(args)
	if(fruit_info == null):
		GlobalSetting.is_show_play_game_in_ai_words = false
		send_message_from_ai("Object {0} does not exist.".format([str(args)]))
		return
	WatermelonPoolData.add_fruit_in_pool(fruit_info.get("id"))
	WatermelonData.change_watermelon_weight_by_id(fruit_info.get("id"))
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Object {0} is generated successfully.".format([str(args)]))
func remove_obj_in_refresh_pool(_args):
	var args = _args.get("args")
	var fruit_info = WatermelonData.get_info_by_name(args)
	if(fruit_info == null):
		GlobalSetting.is_show_play_game_in_ai_words = false
		send_message_from_ai("Object {0} does not exist.".format([str(args)]))
		return
	if (!WatermelonPoolData.remove_fruit_in_pool(fruit_info.get("id"))):
		WatermelonData.set_watermelon_weight_by_name(fruit_info.get("name"), 0)
		send_message_from_ai("Cannot be deleted, at least one object must be generated.")
		return
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Object {0} is successfully deleted.".format([str(args)]))
func add_bomb_in_refresh_pool():
	var prop_info = PropData.get_info_by_name("Bomb")
	if(prop_info == null):
		GlobalSetting.is_show_play_game_in_ai_words = false
		send_message_from_ai("Bomb does not exist.")
		return
	WatermelonPoolData.add_prop_in_pool(prop_info.get("id"))
	PropData.change_prop_weight_by_name("Bomb")
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Bomb is generated successfully.")
func remove_bomb_in_refresh_pool():
	var prop_info = PropData.get_info_by_name("Bomb")
	if(prop_info == null):
		GlobalSetting.is_show_play_game_in_ai_words = false
		send_message_from_ai("Bomb does not exist.")
		return
	WatermelonPoolData.remove_prop_in_pool(prop_info.get("id"))
	PropData.change_prop_weight_by_name("Bomb")
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Bomb is successfully deleted.")
func add_lightning_in_refresh_pool():
	var prop_info = PropData.get_info_by_name("Lightning")
	if(prop_info == null):
		GlobalSetting.is_show_play_game_in_ai_words = false
		send_message_from_ai("Lightning does not exist.")
		return
	WatermelonPoolData.add_prop_in_pool(prop_info.get("id"))
	PropData.change_prop_weight_by_name("Lightning")
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Lightning is generated successfully.")
func remove_lightning_in_refresh_pool():
	var prop_info = PropData.get_info_by_name("Lightning")
	if(prop_info == null):
		GlobalSetting.is_show_play_game_in_ai_words = false
		send_message_from_ai("Lightning does not exist.")
		return
	WatermelonPoolData.remove_prop_in_pool(prop_info.get("id"))
	PropData.change_prop_weight_by_name("Lightning")
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Lightning is successfully deleted.")
func add_freeze_in_refresh_pool():
	var prop_info = PropData.get_info_by_name("Freeze")
	if(prop_info == null):
		GlobalSetting.is_show_play_game_in_ai_words = false
		send_message_from_ai("Freeze does not exist.")
		return
	WatermelonPoolData.add_prop_in_pool(prop_info.get("id"))
	PropData.change_prop_weight_by_name("Freeze")
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Freeze is generated successfully.")
func remove_freeze_in_refresh_pool():
	var prop_info = PropData.get_info_by_name("Freeze")
	if(prop_info == null):
		GlobalSetting.is_show_play_game_in_ai_words = false
		send_message_from_ai("Freeze does not exist.")
		return
	WatermelonPoolData.remove_prop_in_pool(prop_info.get("id"))
	PropData.change_prop_weight_by_name("Freeze")
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Freeze is successfully deleted.")

#score
func open_fruit_score_panel(_args):
	var args = _args.get("args")
	AiHelper.open_score_panel_by_fruit(args)
func open_prop_score_panel(_args):
	var args = _args.get("args")
	AiHelper.open_score_panel_by_prop(args)

#power
var default_power_val = 10
func increase_freeze_power():
	increase_prop_power("Freeze")
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Successfully increase Freeze Power")
func decrease_freeze_power():
	decrease_prop_power("Freeze")
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Successfully decrease Freeze Power")
func increase_lightning_power():
	increase_prop_power("Lightning")
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Successfully increase Lightning Power")
func decrease_lightning_power():
	decrease_prop_power("Lightning")
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Successfully decrease Lightning Power")
func increase_prop_power(_prop_name):
	var freeze_info = PropData.get_info_by_name(_prop_name)
	var area = freeze_info.get("area")
	area +=default_power_val
	if (area >100): area = 100
	PropData.change_prop_area_by_name(_prop_name, area)
func decrease_prop_power(_prop_name):
	var freeze_info = PropData.get_info_by_name(_prop_name)
	var area = freeze_info.get("area")
	area -=default_power_val
	if (area <10): area = 10
	PropData.change_prop_area_by_name(_prop_name, area)

#prop
func delete_all_prop(_args):
	PropData.set_all_count(0)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Successfully deleted all power ups")
func set_prop_count(_args):
	var args = _args.get("args")
	PropData.set_all_count(args)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Successfully modified the number of all power ups")
func reduce_prop_count(_args = {"args": -1}):
	var args = _args.get("args")
	PropData.add_all_count_count(args)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Successfully reduce the number of all power ups")
func add_prop_count(_args = {"args": 1}):
	var args = _args.get("args")
	if (args == null):
		args = _args.get("multiplier")
		if (args == null):
			send_message_from_ai("An unexpected mistake")
			return
		PropData.add_all_count_multiply(args)
	else:
		PropData.add_all_count_count(args)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Successfully  the number of all power ups")
#####increase
func increase_bomb_count(_args = {"args": 1}):
	var args = _args.get("args")
	if (args == null):
		args = _args.get("multiplier")
		if (_error_check(_args, "multiplier")): return
		PropData.change_prop_count_multiply_by_name("Bomb", args)
	else:
		var info = PropData.get_info_by_name("Bomb")
		var count = info.get("count")
		count +=args
		count = max(count, 0)
		PropData.change_prop_count_by_id(info.get("id"), count)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Succeeded in increase the number of bombs")
func increase_swap_card_count(_args = {"args": 1}):
	var args = _args.get("args")
	if (args == null):
		args = _args.get("multiplier")
		if (_error_check(_args, "multiplier")): return
		PropData.change_prop_count_multiply_by_name("Swap Card", args)
	else:
		var info = PropData.get_info_by_name("Swap Card")
		var count = info.get("count")
		count +=args
		count = max(count, 0)
		PropData.change_prop_count_by_id(info.get("id"), count)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Succeeded in increase the number of swap card")
func increase_lightning_count(_args = {"args": 1}):
	var args = _args.get("args")
	if (args == null):
		args = _args.get("multiplier")
		if (_error_check(_args, "multiplier")): return
		PropData.change_prop_count_multiply_by_name("Lightning", args)
	else:
		var info = PropData.get_info_by_name("Lightning")
		var count = info.get("count")
		count +=args
		count = max(count, 0)
		PropData.change_prop_count_by_id(info.get("id"), count)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Succeeded in increase the number of lightning")
func increase_freeze_count(_args = {"args": 1}):
	var args = _args.get("args")
	if (args == null):
		args = _args.get("multiplier")
		if (_error_check(_args, "multiplier")): return
		PropData.change_prop_count_multiply_by_name("Freeze", args)
	else:
		var info = PropData.get_info_by_name("Freeze")
		var count = info.get("count")
		count +=args
		count = max(count, 0)
		PropData.change_prop_count_by_id(info.get("id"), count)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Succeeded in increase the number of freeze")
#####reduce
func reduce_bomb_count(_args = {"args": 1}):
	var args = _args.get("args")
		
	var info = PropData.get_info_by_name("Bomb")
	var count = info.get("count")
	if (args == "all"):
		count =0
	else:
		count -=args
	count = max(count, 0)
	PropData.change_prop_count_by_id(info.get("id"), count)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Succeeded in reducing the number of bombs")
func reduce_swap_card_count(_args = {"args": 1}):
	var args = _args.get("args")
	var info = PropData.get_info_by_name("Swap Card")
	var count = info.get("count")
	if (args == "all"):
		count =0
	else:
		count -=args
	count = max(count, 0)
	PropData.change_prop_count_by_id(info.get("id"), count)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Succeeded in reducing the number of swap card")
func reduce_lightning_count(_args = {"args": 1}):
	var args = _args.get("args")
	var info = PropData.get_info_by_name("Lightning")
	var count = info.get("count")
	if (args == "all"):
		count =0
	else:
		count -=args
	count = max(count, 0)
	PropData.change_prop_count_by_id(info.get("id"), count)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Succeeded in reducing the number of lightning")
func reduce_freeze_count(_args = {"args": 1}):
	var args = _args.get("args")
	var info = PropData.get_info_by_name("Freeze")
	var count = info.get("count")
	if (args == "all"):
		count =0
	else:
		count -=args
	count = max(count, 0)
	PropData.change_prop_count_by_id(info.get("id"), count)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Succeeded in reducing the number of freeze")
func set_bomb_count(_args):
	var args = _args.get("args")
	var info = PropData.get_info_by_name("Bomb")
	PropData.change_prop_count_by_id(info.get("id"), args)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Successfully modified the number of bombs")
func set_swap_card_count(_args):
	var args = _args.get("args")
	var info = PropData.get_info_by_name("Swap Card")
	PropData.change_prop_count_by_id(info.get("id"), args)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Successfully modified the number of swap card")
func set_lightning_count(_args):
	var args = _args.get("args")
	var info = PropData.get_info_by_name("Lightning")
	PropData.change_prop_count_by_id(info.get("id"), args)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Successfully modified the number of lightning")
func set_freeze_count(_args):
	var args = _args.get("args")
	var info = PropData.get_info_by_name("Freeze")
	PropData.change_prop_count_by_id(info.get("id"), args)
	GlobalSetting.is_show_play_game_in_ai_words = true
	send_message_from_ai("Successfully modified the number of freeze")


func _error_check(_dic, _args):
	if (_dic.get(_args) == null):
		send_message_from_ai("An unexpected mistake")
		return true
	else:
		return false



