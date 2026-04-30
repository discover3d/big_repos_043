extends Node

var condition_pic_path
var user_condition_pic_path

var content

func init():
	content = self.get_node("ScrollContainer/GridContainer/Content")
	condition_pic_path = TableManager.get_path_by_name("condition_picture")
	refresh()

func refresh():
	var arr_size = GameManager.user_condition_pic_info.size()
	var grid_container = self.get_node("ScrollContainer/GridContainer")
	var child_count = grid_container.get_child_count()
	var max_count = max(arr_size, child_count)
	for k in max_count:
		var _content
		if (k >= arr_size):
			grid_container.get_child(k).visible = false
			continue
		elif (k >= child_count):
			_content = content.duplicate()
			grid_container.add_child(_content)
		else:
			_content = grid_container.get_child(k)
		_content.info = GameManager.user_condition_pic_info[k]
		_content.picture_panel = self
		_content.visible = true
		_content.init()
	#加载一个空的
	add_empty_content()

func add_empty_content():
	var _content = content.duplicate()
	self.get_node("ScrollContainer/GridContainer").add_child(_content)
	_content.info = null
	_content.picture_panel = self
	_content.visible = true
	_content.init()
