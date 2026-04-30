extends Node2D

var tween
var explosion

var sprite_list = []

func init():
	sprite_list = self.get_node("Sprite").get_children()
	tween = self.get_node("Tween")
	explosion = sprite_list[get_sprite_list_index()]
	self.get_node("Sprite").rotation_degrees = randi() %360
	

func get_sprite_list_index():
	return randi() %sprite_list.size()

func play_explosion_animation(pos):
	# 设置初始大小和位置
	explosion.global_position = pos
	explosion.scale = Vector2() # 或者使用一个很小的非零向量
	explosion.modulate = Color(1, 1, 1, 1) # 完全不透明
	explosion.visible = true

	# 放大动画
	tween.interpolate_property(explosion, "scale",
							   explosion.scale, Vector2(1, 1), # 目标大小1:1
							   0.5, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)

	# 渐隐动画
	tween.interpolate_property(explosion, "modulate",
							   Color(1, 1, 1, 1), Color(1, 1, 1, 0), # 从不透明到透明
							   0.5, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT, 0.5) # 开始渐隐的延迟
	
	# 开始动画
	tween.start()

	# 在动画完成后隐藏Sprite
	tween.connect("tween_completed", self, "_on_explosion_tween_completed")

func _on_explosion_tween_completed(_tween, _key):
	# 可能需要检测是不是正确的key，如果你有多个动画
	if (_key == ":modulate"):
		self.queue_free()
#	explosion.visible = false
#	tween.disconnect("tween_completed", self, "_on_explosion_tween_completed")
