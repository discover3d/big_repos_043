extends Node

var anim
func init():
	anim = self.get_node("AnimatedSprite")
	anim.connect("animation_finished", self, "_on_animation_finished_callback")
	anim.play()

func _on_animation_finished_callback():
	self.queue_free()
