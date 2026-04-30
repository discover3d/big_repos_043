extends RigidBody2D

var info
var game_control

var compound_formula ={}
var adjoin_id = []

func init():
	compound_formula = CompoundWatermelonData.get_compound_formula_by_id(str(info.get("id")))
	adjoin_id = CompoundWatermelonData.get_adjoin_by_id(str(info.get("id")))
	self.gravity_scale = GameSetting.gravity_scale
	init_appearance()
	self.connect("body_entered", self, "on_body_entered")
	self.connect("body_exited", self, "on_body_exited")

func init_appearance():
	self.get_node("Sprite").scale = Vector2(info.size, info.size)
	self.get_node("CollisionShape2D").scale = Vector2(info.size, info.size)
	self.get_node("Sprite/TextureRect").texture = ResourceManager.load(info.name, info.pic)

var collision_obj = []
var is_check_scheduled = false

func on_body_entered(_body):
	if (game_control.current_watermelon == null &&GameSetting.drop_count !=-1):
		game_control.generate_watermelon(game_control.get_next_watermelon_index())
	if (_body.collision_layer != 1): return
	collision_obj.append(_body)
	check_compound([], [])
	
func on_body_exited(_body):
	if(_body.collision_layer != 1): return
	collision_obj.erase(_body)

var is_utilize = false
func check_compound(_watermelon_list, _arr):
	if (_watermelon_list.size() >6): return
	if (is_utilize): return
	if (is_freeze): return
	_watermelon_list.append(self)
	_arr.append(info.get("id"))
	
	var arr_list = _arr.duplicate()
	var watermelon_list = _watermelon_list.duplicate()
	for k in collision_obj:
		if (k.is_freeze): continue
		var is_has = false
		for kk in _watermelon_list:
			if (k == kk):
				is_has = true
				break
		if (is_has): continue
		arr_list.append(k.info.get("id"))
		var compound_id = CompoundWatermelonData.check_can_compound(arr_list)
		watermelon_list.append(k)
		if (compound_id != ""):
			for watermelon in watermelon_list:
				watermelon.is_utilize = true
			game_control.add_watermelons_list(watermelon_list)
			game_control.add_watermelons_list(compound_id)
			return
	
	for k in collision_obj:
		if (k.is_freeze): continue
		var is_has = false
		for kk in _watermelon_list:
			if (k == kk):
				is_has = true
				break
		if (is_has): continue
		var _arr_list = _arr.duplicate()
		_arr_list.append(k.info.get("id"))
		var compound_id = CompoundWatermelonData.check_can_compound(_arr_list)
		if (compound_id != ""):
			watermelon_list = _watermelon_list.duplicate()
			watermelon_list.append(k)
			for watermelon in watermelon_list:
				watermelon.is_utilize = true
			game_control.add_watermelons_list(watermelon_list)
			game_control.add_watermelons_list(compound_id)
			return
		
	for k in collision_obj:
		if (k.is_freeze): continue
		k.check_compound(_watermelon_list, _arr)

func freee():
	game_control.generate_compound_effect(self.global_position)
	self.queue_free()

var is_freeze = false
func freeze():
	is_freeze = true
	time = 0
	self.mode = RigidBody2D.MODE_STATIC
	self.get_node("Sprite/TextureRect/Effect").visible = true

var timer = 10
var time = 0
func _process(delta):
	if (!is_freeze): return
	time +=delta
	if (time >=timer):
		is_freeze = false
		time = 0
		self.mode = RigidBody2D.MODE_RIGID
		self.get_node("Sprite/TextureRect/Effect").visible = false
		


