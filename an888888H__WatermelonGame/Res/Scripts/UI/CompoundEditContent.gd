extends Node

var compound_edit

var info
var index
func init():
	self.get_node("TextureRect").texture = ResourceManager.load(info.get("name"), info.get("pic"))
	if (!self.get_node("Button").is_connected("button_down", self, "on_remove_compound_condition")):
		self.get_node("Button").connect("button_down", self, "on_remove_compound_condition")
func on_remove_compound_condition():
	compound_edit.emit_signal("_evnet_remove_compound", index, info.get("id"))
