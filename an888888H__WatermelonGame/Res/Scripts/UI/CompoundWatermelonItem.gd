extends Panel

var info = {}

func init():
	self.get_node("TextureRect").texture = ResourceManager.load(info.get("name"), info.get("pic"))
	self.connect("gui_input", self, "on_gui_input")

var copy_node = null
func on_gui_input(_event: InputEvent):
	if (_event.is_action_pressed("touch")):
		GlobalSetting.set_selected_info_by_compound(info)
		copy_node = self.get_node("TextureRect").duplicate()
		self.get_parent().get_parent().get_parent().add_child(copy_node, true)
	elif (_event.is_action_released("touch")):
		copy_node.queue_free()
		copy_node = null
		GlobalSetting.emit_signal("_event_touch_end")
		call_deferred("action_released")
	if (copy_node != null):
		copy_node.rect_global_position = get_global_mouse_position()

func action_released():
	delayed_function_call(0.1)

func delayed_function_call(delay):
	# 等待指定的延迟时间
	yield(get_tree().create_timer(delay), "timeout")
	GlobalSetting.set_selected_info_by_compound(null)
