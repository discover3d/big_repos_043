extends Node

var anim_h
var anim_v
var size_x
var size_y
func init():
	anim_h = self.get_node("Hor")
	anim_v = self.get_node("Ver")
	anim_h.connect("animation_finished", self, "_on_animation_finished_callback")
	anim_h.play()
	anim_v.play()

	anim_h.scale.x = size_x
	anim_v.scale.y = size_y

func _on_animation_finished_callback():
	self.queue_free()
