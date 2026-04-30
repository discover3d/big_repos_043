extends Node

var compound_edit

var info

func init():
	self.get_node("Texture").texture = ResourceManager.load(info.get("name"), info.get("pic"))
	self.get_node("Label").text = info.get("name")
	self.get_node("Button").connect("button_down", self, "on_add_compound_condition")
	
	self.visible = true
	
func on_add_compound_condition():
	compound_edit.emit_signal("_event_add_compound", info.get("id"))
