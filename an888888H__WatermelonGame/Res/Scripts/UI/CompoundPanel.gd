extends Node

enum _open_type{
	materials = 1,
	products = 2
}

var scroll_container
var item_path ="res://Res/Prefabs/UI/CompoundItem.tscn"

var num = 1

var add_item_btn
signal _event_refresh
signal _event_change_data

func _ready():
	self.connect("_event_refresh", self, "on_refresh")
	self.connect("_event_change_data", self, "on_change_data")
	scroll_container = self.get_node("NinePatchRect/ScrollContainer/VBoxContainer")
	add_item_btn = self.get_node("NinePatchRect/ScrollContainer/VBoxContainer/AddItem/Button")
	add_item_btn.connect("button_down", self, "on_add_empty_item")
	refresh()
	call_deferred("set_add_item_index")
func on_change_data(_change_type, _materials, _products, _after):
	print("____________")
func on_refresh():
	save_data()
	refresh()
func save_data():
	for k in CompoundWatermelonData.property_dic:
		var index = -1
		var val = CompoundWatermelonData.property_dic[k]
		for kk in val:
			index +=1
			if(kk.size() == 0):
				val[index] = [-1]

func refresh():
	num = 1
	var index = -1
	for k in scroll_container.get_children():
		if (k.name == "AddItem"): continue
		k.visible = false
	for k in CompoundWatermelonData.property_dic:
		var val = CompoundWatermelonData.property_dic[k]
		for kk in val:
			index +=1
			var obj
			if (index >=scroll_container.get_child_count()):
				obj = load(item_path).instance()
				call_deferred("set_parent", scroll_container, obj)
			else:
				obj = scroll_container.get_child(index)
				if (obj.name == "AddItem"):
					index +=1
					if (index >=scroll_container.get_child_count()):
						obj = load(item_path).instance()
						call_deferred("set_parent", scroll_container, obj)
			obj.num = num
			obj.materials_info = kk
			obj.products_info = k
			obj.compound_panel = self
			obj.visible = true
			obj.init()
			num +=1

func set_parent(_parent, _child):
	_parent.add_child(_child)

func on_add_empty_item():
	add_empty_item()
	call_deferred("set_add_item_index")
func add_empty_item():
	if (!CompoundWatermelonData.add_empty_data()): return
	
	refresh()
#	var item = load(item_path).instance()
#	call_deferred("set_parent", scroll_container, item)
#	item.num = num
#	item.materials_info = [-1]
#	item.products_info = "-1"
#	item.init()
#	num +=1

func set_add_item_index():
	add_item_btn.get_parent().raise()
