extends "res://Res/Scripts/Prop/Prop.gd"

func init():
	.init()
	
	self.connect("body_entered", self, "on_body_entered")

var bomb_effect_path = "res://Res/Images/Effect/Bomb/BombEffect.tscn"

var is_free = false
func on_body_entered(_body):
	if (game_control.current_watermelon == null &&GameSetting.drop_count !=-1):
		game_control.generate_watermelon(game_control.get_next_watermelon_index())
	if (is_free): return
	if (_body.collision_layer == 1 || _body.collision_layer == 2):
		is_free = true
		var bomb_effect = load(bomb_effect_path).instance()
		game_control.call_deferred("set_parent", self.get_parent(), bomb_effect)
		bomb_effect.position = self.position
		bomb_effect.size = info.area
		bomb_effect.init()
		game_control.generate_compound_effect(_body.global_position)
		_body.queue_free()
		self.queue_free()
	elif (_body.collision_layer == 1 <<30):
		is_free = true
		var bomb_effect = load(bomb_effect_path).instance()
		game_control.call_deferred("set_parent", self.get_parent(), bomb_effect)
		bomb_effect.position = self.position
		bomb_effect.size = info.area
		bomb_effect.init()
		self.queue_free()
