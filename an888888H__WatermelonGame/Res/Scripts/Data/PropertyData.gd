extends "res://Src/Scripts/Data/Data.gd"

var count = {}
func add_count_by_type(_type, _count):
	var type = str(_type)
	if (count.has(type) == false):
		count[type] = _count
	else:
		var last_count = count.get(type)
		last_count +=_count
		#等于0清除所有
		if (_count == 0):
			last_count = 0
		count[type] = max(last_count, 0)
	modify_data("count", count)
func modify_count_by_type(_type, _count):
	var type = str(_type)
	count[type] = _count
	modify_data("count", count)
func get_count_by_type(_type):
	var type = str(_type)
	if (count.has(type) == false):
		return 0
	return count.get(type)
func get_all_count():
	var _count = 0
	for k in count:
		_count +=count[k]
	return _count
func remove_count():
	for k in count:
		count[k] = 0
	modify_data("count", count)
func replace_count_by_type(_from, _to):
	var from = str(_from)
	var to = str(_to)
	var from_count = get_count_by_type(from)
	var to_count = get_count_by_type(to)
	modify_count_by_type(from, 0)
	modify_count_by_type(to, to_count +from_count)
	modify_data("count", count)
func replace_all(_to):
	var _count = get_all_count()
	var to = str(_to)
	for k in count:
		if (to == k):
			count[k] = _count
			continue
		count[k] = 0
	modify_data("count", count)

