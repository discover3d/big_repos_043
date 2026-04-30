extends Panel

var number_pic_path = "res://Src/images/Score/"
var decade_texture
var the_unit_texture

func _ready():
	self.get_parent().get_parent().connect("_event_bird_count_change", self, "_on_bird_count_change_callback")
	decade_texture = self.get_node("Decade")
	the_unit_texture = self.get_node("TheUnit")

func _on_bird_count_change_callback(_current_number):
	var decade = 0
	var the_unit = 0
	if (_current_number >9): #大于9
		decade = int(_current_number /10)
		the_unit = _current_number %10
	else:
		the_unit = _current_number
	
	var decade_texture_path = number_pic_path +String(decade) +".png"
	var the_unit_texture_path = number_pic_path +String(the_unit) +".png"
	decade_texture.texture = ResourceLoader.load(decade_texture_path)
	the_unit_texture.texture = ResourceLoader.load(the_unit_texture_path)
	
	
