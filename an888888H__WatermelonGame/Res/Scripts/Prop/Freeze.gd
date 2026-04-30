extends "res://Res/Scripts/Prop/Prop.gd"

func init():
	.init()
	
	self.connect("body_entered", self, "on_body_entered")

var freeze_area_path = "res://Res/Prefabs/Prop/FreezeArea.tscn"
var freeze_effect_path = "res://Res/Images/Effect/Freeze/FreezeEffect.tscn"

func on_body_entered(_body):
	if (game_control.current_watermelon == null &&GameSetting.drop_count !=-1):
		game_control.generate_watermelon(game_control.get_next_watermelon_index())
	
	var freeze_area = load(freeze_area_path).instance()
	game_control.call_deferred("set_parent", self.get_parent(), freeze_area)
	freeze_area.position = self.position
	freeze_area.area = info.area
	freeze_area.init()
	var freeze_effect = load(freeze_effect_path).instance()
	game_control.call_deferred("set_parent", self.get_parent(), freeze_effect)
	freeze_effect.position = self.position
	freeze_effect.size = info.area *0.1
	freeze_effect.init()

	self.queue_free()
