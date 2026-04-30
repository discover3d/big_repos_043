extends Node

var area = 1
func init():
	init_area()
	self.get_node("Area2D").connect("body_entered", self, "on_body_entered")
func init_area():
	self.get_node("Area2D/Area").scale.x = area
	self.get_node("Area2D/Area").scale.y = area

var collision_obj = []
func on_body_entered(_body):
	if (_body.collision_layer != 1): return
	collision_obj.append(_body)

var time = 0
var timer = 0.1
var is_release = false
func _process(delta):
	if (is_release): return
	time += delta
	if (time >= timer):
		is_release = true
		freeze_all_obj()
		self.queue_free()

func freeze_all_obj():
	for k in collision_obj:
		if (!is_instance_valid(k)): continue
		k.freeze()
