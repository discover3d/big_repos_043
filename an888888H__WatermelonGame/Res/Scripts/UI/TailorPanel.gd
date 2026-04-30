extends Panel

var texture_rect
var texture_rect2
var points = PoolVector2Array()  #存储裁剪路径

var reset_btn
var confirm_btn
var custom_pic_btn
var put_into_use_btn

func _ready():
	GameSetting.tailor_panel = self
	reset_btn = self.get_node("Reset")
	reset_btn.connect("button_down", self, "on_repaint")
	confirm_btn = self.get_node("Confirm")
	confirm_btn.connect("button_down", self, "on_confirm")
	custom_pic_btn = self.get_node("CustomPicture")
	custom_pic_btn.connect("button_up", self, "on_custom_pic")
	put_into_use_btn = self.get_node("PutIntoUse")
	put_into_use_btn.connect("button_down", self, "on_put_into_use")
	
	texture_rect = self.get_node("TextureRect")
	texture_rect.connect("draw", self, "_on_DecoNode_draw")
	texture_rect.update()
	texture_rect2 = self.get_node("TextureRect2")
	
	FileUtility.connect("_event_texture_load_over", self, "on_texture_load_over")

func on_texture_load_over(_texture, _info):
	if (_texture == null):
		FileUtility.emit_signal("_event_texture_custom_over", null, _info)
		return
	self.open(_texture)
	
func open(_texture):
	self.visible = true
	on_repaint()
	texture_rect.texture = _texture
	texture_rect2.texture = _texture

func on_repaint():
	points.resize(0)
	texture_rect.update()
	drawing_finished = true
	texture_rect.visible = true
	texture_rect2.visible = false
	custom_pic_btn.visible = true

func on_confirm():
	texture_rect.visible = false
	texture_rect2.visible = true
	custom_pic_btn.visible = false
	if(points.size() <=1):
		texture_rect2.texture = texture_rect.texture
		return
	
	var cropped_image = crop_image_to_polygon(texture_rect.texture.get_data(), points)
	if cropped_image:
		yield(get_tree(), "idle_frame")  #一定要， 不然会得到一个黑色图像
		var cropped_texture = ImageTexture.new()
		cropped_texture.create_from_image(cropped_image, Texture.FLAG_FILTER | Texture.FLAG_REPEAT)
		# 下面创建一个精灵节点显示裁剪后的纹理
		texture_rect2.texture = cropped_texture
func on_custom_pic():
	points.resize(0)
	texture_rect.update()
	drawing_finished = false
func on_put_into_use():
	FileUtility.emit_signal("_event_texture_custom_over", texture_rect2.texture, "success")
	self.visible = false

var drawing_finished = true
var is_pressed = false
var touch_last_position = Vector2.ZERO
func _input(event):
	if (event is InputEventMouseButton):
		if (event.button_index == BUTTON_LEFT and event.pressed):
			is_pressed = true
			touch_last_position = event.position
			if (drawing_finished): return
			# 当用户点击鼠标左键时，开始绘制
			points.push_back(texture_rect.get_local_mouse_position())
		elif (event.button_index == BUTTON_LEFT and !event.pressed and is_pressed):
			is_pressed = false
			touch_last_position = Vector2.ZERO
			if (drawing_finished): return
			# 当用户放开鼠标左键时，结束绘制
			drawing_finished = true
			# 自动闭合路径
			if points.size() > 2 and points[0].distance_to(points[-1]) > 10:
				points.push_back(points[0]) # 闭合路径
				texture_rect.update()
	elif (event is InputEventMouseMotion and is_pressed):
		if (drawing_finished):
			#图片移动
			var tex_rect
			if(texture_rect.visible):
				tex_rect = texture_rect
			elif (texture_rect2.visible):
				tex_rect = texture_rect2
			
			if (touch_last_position == Vector2.ZERO):
				touch_last_position = event.position
				return
			
			var touch_delta = event.position -touch_last_position
			tex_rect.rect_position += touch_delta *0.5
			
			touch_last_position = event.position
		else:
			# 当用户拖动鼠标时，更新路径
			points.push_back(texture_rect.get_local_mouse_position())
			texture_rect.update()

func _on_DecoNode_draw():
	for i in range(0, points.size() - 1):
		texture_rect.draw_line(points[i], points[i + 1], Color(1, 0, 0), 2)

# 裁剪图片到多边形的函数
func crop_image_to_polygon(image: Image, polygon: PoolVector2Array) -> Image:
	image.lock() # 锁定图像以进行像素操作
	var result_image = Image.new()
	result_image.convert(Image.FORMAT_RGBA8)# 确保图像是正确的格式
	result_image.create(image.get_width(), image.get_height(), false, image.get_format())
	result_image.fill(Color(0, 0, 0, 0)) # 设置透明背景
	
	# 计算裁剪区域的边界
	var rect_min = polygon[0]
	var rect_max = polygon[0]
	for point in polygon:
		rect_min.x = min(rect_min.x, point.x)
		rect_min.y = min(rect_min.y, point.y)
		rect_max.x = max(rect_max.x, point.x)
		rect_max.y = max(rect_max.y, point.y)

	result_image.lock()
	# 遍历图像的每个像素，判断是否在多边形内部
	for y in range(int(rect_min.y), int(rect_max.y)):
		for x in range(int(rect_min.x), int(rect_max.x)):
			if x >= 0 and y >= 0 and x < image.get_width() and y < image.get_height():
				if is_point_in_polygon(Vector2(x, y), polygon):
					var color = image.get_pixel(x, y)
					result_image.set_pixel(x, y, color)

	result_image.unlock()
	image.unlock() # 解锁图像
	
	result_image = trim_transparent_edges(result_image)
	return result_image

# 判断点是否在多边形内的函数
func is_point_in_polygon(point: Vector2, polygon: PoolVector2Array) -> bool:
	# 你可以使用 Godot 内置的方法来判断这一点
	return Geometry.is_point_in_polygon(point, polygon)

func get_non_transparent_area_bounds(image: Image) -> Rect2:
	image.lock()

	var bounds = Rect2(0, 0, image.get_width(), image.get_height())

	var min_x = bounds.end.x
	var max_x = 0
	var min_y = bounds.end.y
	var max_y = 0

	for y in range(bounds.size.y):
		for x in range(bounds.size.x):
			if image.get_pixel(x, y).a > 0:
				min_x = min(x, min_x)
				max_x = max(x, max_x)
				min_y = min(y, min_y)
				max_y = max(y, max_y)

	image.unlock()

	if min_x > max_x or min_y > max_y:
		return Rect2(0, 0, 0, 0)  # No non-transparent pixels found

	return Rect2(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1)

func crop_image_to_bounds(image: Image, bounds: Rect2) -> Image:
	print(bounds)
	var cropped = image.get_rect(bounds)
	return cropped

func trim_transparent_edges(image: Image) -> Image:
	var bounds = get_non_transparent_area_bounds(image)
	var trimmed_image = crop_image_to_bounds(image, bounds)
	return trimmed_image




