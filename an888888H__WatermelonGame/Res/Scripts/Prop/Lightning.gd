extends "res://Res/Scripts/Prop/Prop.gd"

func init():
	.init()
	
	self.connect("body_entered", self, "on_body_entered")

var lightning_area_path = "res://Res/Prefabs/Prop/LightningArea.tscn"
var lightning_effect_path = "res://Res/Images/Effect/Lightning/LightningEffect.tscn"

func on_body_entered(_body):
	if (game_control.current_watermelon == null &&GameSetting.drop_count !=-1):
		game_control.generate_watermelon(game_control.get_next_watermelon_index())
	
	var light_area = load(lightning_area_path).instance()
	game_control.call_deferred("set_parent", self.get_parent(), light_area)
	light_area.position = self.position
	light_area.area = info.area
	light_area.init()
	
	var lightning_effect =load(lightning_effect_path).instance()
	game_control.call_deferred("set_parent", self.get_parent(), lightning_effect)
	lightning_effect.position = self.position
	lightning_effect.size_x = info.area *0.1
	lightning_effect.size_y = info.area *0.1
	lightning_effect.init()

	self.queue_free()
