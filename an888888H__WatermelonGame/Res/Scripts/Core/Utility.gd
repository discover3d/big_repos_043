extends Node

#func _ready():
#	var polygon_points = [
#		Vector2(100, 100),
#		Vector2(200, 100),
#		Vector2(200, 200),
#		Vector2(100, 200)
#	]  # 用于表示区域的多边形的点坐标
#	var point = Vector2(150, 150)
#	print(is_point_in_polygon(point, polygon_points))
#	pass

func is_point_in_polygon(point, polygon_points) ->bool:
	var n = polygon_points.size()
	var inside = false

	for i in range(n):
		var j = (i + 1) % n
		var vertex_i = polygon_points[i]
		var vertex_j = polygon_points[j]

		if (
			(vertex_i.y > point.y) != (vertex_j.y > point.y) &&
			(point.x < (vertex_j.x - vertex_i.x) * (point.y - vertex_i.y) / (vertex_j.y - vertex_i.y) + vertex_i.x)
		):
			inside = !inside

	return inside

func array_equivalence(_arr_a, _arr_b) ->bool:
	_arr_a.sort()
	_arr_b.sort()
	if (_arr_a.size() != _arr_b.size()): return false
	for k in _arr_a.size():
		if (_arr_a[k] != _arr_b[k]): return false
		
	return true
	
	
	
	
	
	

