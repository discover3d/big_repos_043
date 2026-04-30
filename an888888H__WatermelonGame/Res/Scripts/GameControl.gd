extends Node2D

var init_pos
var current_watermelon
var watermelon_pool
var next_watermelon_index = 0
func get_next_watermelon_index():
	return next_watermelon_index

signal _event_collision_obs
var is_can_button = true
func _ready():
	init_refresh_pool()
	init_fruit_drop_num()
	init_pos = self.get_parent().get_node("GameCanvasLayer/InitPos")
	record_pos = init_pos.position
	watermelon_pool = self.get_parent().get_node("GameCanvasLayer/WatermelonPool")
	init_watermelon()
	self.connect("_event_collision_obs", self, "load_watermelon")
	GlobalSetting.connect("_event_use_prop", self, "on_use_prop")

func init_fruit_drop_num():
	current_generate_count = GameSetting.drop_count

var is_press = false
func _unhandled_input(_event):
	if (GlobalSetting.game_is_pause()):
		is_press = false
		return
	if (_event.is_action_pressed("touch")):
		if(current_watermelon == null || !is_instance_valid(current_watermelon)): return
		if (!is_can_button): return
		if (GameSetting.game_mode != GameSetting._game_mode.expert):
			is_can_button = false
		is_press = true
	elif (_event.is_action_released("touch")):
		if (!is_press): return
		is_press = false
		current_generate_count = 0

var timer = 0
var time_load = 0.5

var record_pos
func set_current_watermelon_drop(_is_set_null = false):
	generate_watermelon(get_next_watermelon_index())
	if (current_watermelon == null): return
	current_watermelon.mode = RigidBody2D.MODE_RIGID
	current_watermelon.get_node("CollisionShape2D").disabled = false
	if (is_instance_valid(current_watermelon)):
#		if (current_watermelon.get_parent() == init_pos):
#			init_pos.remove_child(current_watermelon)
		if (current_watermelon.get_parent() == null):
			watermelon_pool.add_child(current_watermelon)
		current_watermelon.global_transform.origin = Vector2(record_pos.x, init_pos.global_position.y)
	if(_is_set_null):
		current_watermelon = null
		return

var watermelons_list = []
func add_watermelons_list(_watermelons_list):
	watermelons_list.append(_watermelons_list)
var current_generate_count = 0
var generate_interval =0.5
var generate_timer = 0
func _process(delta):
	if (GlobalSetting.game_is_pause()): return
	if (is_press):
		if (GameSetting.game_mode == GameSetting._game_mode.expert):
			move_init_pos(get_global_mouse_position())
		else:
			move_watermelon(get_global_mouse_position())
	if(is_generate_watermelon):
		timer +=delta
		if (timer >= time_load):
			timer = 0
			is_generate_watermelon = false
			load_watermelon(generate_watermelon_level)
			generate_watermelon_level =-2
	if (current_generate_count <GameSetting.drop_count):
		generate_timer +=delta
		if (generate_timer >=generate_interval):
			generate_timer = 0
			current_generate_count +=1
			if (current_generate_count == GameSetting.drop_count):
				set_current_watermelon_drop(true)
				is_can_button = true
			else:
				set_current_watermelon_drop()
	if (GameSetting.drop_count == -1):
		generate_timer +=delta
		if (generate_timer >=generate_interval):
			generate_timer = 0
			set_current_watermelon_drop()

	if (watermelons_list.size() > 1):
		var watermelons = watermelons_list[0]
		var compound_id = watermelons_list[1]
		for k in watermelons:
			if (k == null || !is_instance_valid(k)):
				watermelons_list.pop_front()
				watermelons_list.pop_front()
				return
		compound_watermelon(watermelons, compound_id)
		watermelons_list.pop_front()
		watermelons_list.pop_front()

func move_watermelon(_pos):
	if (current_watermelon == null || !is_instance_valid(current_watermelon)): return
	current_watermelon.global_position.x = move_toward(current_watermelon.global_position.x, _pos.x, 70)
	var clamped_pos = clamp_position_within_view(current_watermelon)
	record_pos = clamped_pos
	current_watermelon.global_position = clamped_pos
func move_init_pos(_pos):
	record_pos = Vector2(_pos.x, init_pos.global_position.y)
	
func clamp_position_within_view(_watermelon):
	var viewport_rect = get_viewport_rect().size
	var sprite = _watermelon.get_node("Sprite")
	var sprite_half_size = sprite.texture.get_size() *sprite.scale *0.5
	var clamped_x = clamp(_watermelon.global_position.x, sprite_half_size.x, viewport_rect.x - sprite_half_size.x)
	return Vector2(clamped_x, _watermelon.global_position.y)

var is_generate_watermelon = false
var generate_watermelon_level = -2
func init_watermelon():
	load_watermelon(0)
	refresh_next_watermelon()
var watermelon_path = "res://Res/Prefabs/Watermelon.tscn"
func generate_watermelon(_level):
	if (generate_watermelon_level != -2): return
	is_generate_watermelon = true
	generate_watermelon_level = _level
	refresh_next_watermelon()
func refresh_next_watermelon():
	next_watermelon_index = get_random_index()
	var texture
	var next_object_info
	if (last_generate_type == _generate_type.fruit):
		next_object_info = WatermelonData.get_info_by_id(next_watermelon_index)
		texture = ResourceManager.load(next_object_info.get("name"), next_object_info.get("pic"))
	elif (last_generate_type == _generate_type.prop):
		next_object_info = PropData.get_info_by_id(next_watermelon_index)
		texture = ResourceManager.load(next_object_info.get("name"), next_object_info.get("pic"))

	GameSetting.game_ui.change_next_fruit(texture)

func load_watermelon(_id = -1):
	var index_random = 0
	if (_id == -1):
		index_random = get_random_index()
	else:
		index_random = _id
	var watermelon_info
	var watermelon
	if (generate_type == _generate_type.fruit):
		watermelon_info = WatermelonData.property_dic[index_random]
		watermelon = load(watermelon_path).instance()
		watermelon.game_control = self
		watermelon.info = watermelon_info
		watermelon.init()
		call_deferred("set_parent", watermelon_pool, watermelon)
		watermelon.global_position = init_pos.global_position
		if (!is_can_button or GameSetting.game_mode == GameSetting._game_mode.expert):
			if (current_watermelon == null):
				watermelon.global_position = init_pos.global_position
			else:
				watermelon.global_position = current_watermelon.global_position
			watermelon.mode = RigidBody2D.MODE_RIGID
			watermelon.get_node("CollisionShape2D").disabled = false
		current_watermelon = watermelon
		
	elif (generate_type == _generate_type.prop):
		load_prop(index_random)
	
var weight_sum =0
enum _generate_type{
	fruit,
	prop
}
var generate_type = _generate_type.fruit
var last_generate_type = _generate_type.fruit
func get_random_index():
	generate_type = last_generate_type
	var total_weight = int(get_total_weight())
	var rand_value = randi() % total_weight
	var cumulative_weight = 0
	for fruit in fruit_weights:
		cumulative_weight += fruit_weights.get(fruit)
		if (rand_value < cumulative_weight):
			last_generate_type = _generate_type.fruit
			return fruit
	for prop in prop_weights:
		cumulative_weight += prop_weights.get(prop)
		if (rand_value < cumulative_weight):
			last_generate_type = _generate_type.prop
			return prop

func get_random_index_exclude_x(_x):
	while(true):
		var rand_value = randi() %refresh_pool.size()
		if (_x != rand_value): return rand_value

func refresh_current_watermelon():
	if (current_watermelon == null): return
	current_watermelon.queue_free()
	var fruit_index = get_random_index_exclude_x(current_watermelon.info.get("id"))
	load_watermelon(fruit_index)

var fruit_weights = {}
var prop_weights = {}
func get_total_weight():
	fruit_weights.clear()
	var sum = 0
	for k in automatic_refresh_pool:
		var info = WatermelonData.get_info_by_id(k)
		sum +=info.get("weight")
		fruit_weights[k] = info.get("weight")
	prop_weights.clear()
	for k in WatermelonPoolData.prop_pool:
		var info = PropData.get_info_by_id(k)
		sum += info.get("weight")
		prop_weights[k] = info.get("weight")
	return sum

var refresh_pool = []
func init_refresh_pool():
	refresh_pool.clear()
	for k in WatermelonPoolData.fruit_pool:
		k = int(k)
		if (automatic_refresh_pool.has(k)): continue
		automatic_refresh_pool.append(k)
	automatic_refresh_pool.sort()
	refresh_pool.append_array(automatic_refresh_pool)
	refresh_pool.append_array(WatermelonPoolData.prop_pool)

var automatic_refresh_pool = []
func add_refresh_pool(_val):
	if (automatic_refresh_pool.has(_val)): return
	if (WatermelonData.get_info_by_id(_val).get("weight") == 0): return
	automatic_refresh_pool.append(_val)
	init_refresh_pool()

func compound_watermelon(_watermelons, _compound_id):
	var pos_sum = Vector2.ZERO
	for k in _watermelons:
		pos_sum +=k.global_position
	add_refresh_pool(int(_compound_id))
	var watermelon_info =WatermelonData.get_info_by_id(int(_compound_id))
	var watermelon = load(watermelon_path).instance()
	watermelon.game_control = self
	watermelon.info = watermelon_info
	generate_compound_effect(pos_sum /_watermelons.size())
	watermelon.global_position = pos_sum /_watermelons.size()
	watermelon.init()
	watermelon.mode = RigidBody2D.MODE_RIGID
	watermelon.get_node("CollisionShape2D").disabled = false
	change_score(watermelon_info.get("score"))
	call_deferred("set_parent", watermelon_pool, watermelon)
	
	for k in _watermelons:
		k.queue_free()

var compound_effect_path = "res://Res/Images/Effect/CompoundEffect.tscn"
func generate_compound_effect(_pos):
	var effect = load(compound_effect_path).instance()
	watermelon_pool.get_parent().add_child(effect)
	effect.init()
	effect.play_explosion_animation(_pos)

func change_score(_score):
	GameSetting.emit_signal("_event_score_changed", _score)

func set_parent(_parent, _node):
	_parent.add_child(_node)

#prop
func on_use_prop(_type):
	if (_type == PropData._prop_type.bomb):
		generate_bomb()
	elif (_type == PropData._prop_type.swap_card):
		refresh_current_watermelon()
	elif (_type == PropData._prop_type.lightning):
		generate_lightning()
	elif (_type == PropData._prop_type.freeze):
		generate_freeze()
func generate_bomb():
	if (current_watermelon == null): return
	current_watermelon.queue_free()
	load_prop(PropData._prop_type.bomb)
func generate_lightning():
	if (current_watermelon == null): return
	current_watermelon.queue_free()
	load_prop(PropData._prop_type.lightning)
func generate_freeze():
	if (current_watermelon == null): return
	current_watermelon.queue_free()
	load_prop(PropData._prop_type.freeze)

var prop_bomb_path = "res://Res/Prefabs/Prop/Bomb.tscn"
var prop_lightning_path = "res://Res/Prefabs/Prop/Lightning.tscn"
var prop_freeze_path = "res://Res/Prefabs/Prop/Freeze.tscn"
func load_prop(_id = -1):
	var prop_info = PropData.get_info_by_id(_id)
	var prop
	if (_id == PropData._prop_type.bomb):
		prop = load(prop_bomb_path).instance()
	elif (_id == PropData._prop_type.lightning):
		prop = load(prop_lightning_path).instance()
	elif (_id == PropData._prop_type.freeze):
		prop = load(prop_freeze_path).instance()
	else:
		return
	prop.game_control = self
	prop.info = prop_info
	prop.init()
	call_deferred("set_parent", watermelon_pool, prop)
	prop.global_position = current_watermelon.global_position
	if (!is_can_button or GameSetting.game_mode == GameSetting._game_mode.expert):
		prop.mode = RigidBody2D.MODE_RIGID
		prop.get_node("CollisionShape2D").disabled = false
	current_watermelon = prop


