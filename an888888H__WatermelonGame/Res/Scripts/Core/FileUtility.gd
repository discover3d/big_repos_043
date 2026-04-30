extends Node

func _ready():
	pass
	
func read_file(_filePass :String) ->Array:
	var file :File = File.new()
	var lines :Array = []
	if (file.open(_filePass, File.READ) == OK):
		while (!file.eof_reached()):
			var line = file.get_line()
			var delimiter = "\t"  # 制表符
			var data = line.split(delimiter)
			data.remove(data.size() -1)
			lines.append(data)
			
	else:
		print("Error 无法打开文件")
		
	file.close()
	
	return lines
	
func write_file_by_arr(_filePass :String, _arr :Array) ->void:
	var file :File = File.new()
	if(file.open(_filePass, File.WRITE) != OK):
		print("无法打开文件以写入:", _filePass)
		file.close()
		return
		
	for line in _arr:
		var field = ""
		for li in line:
			field += li
			field += "\t"
		file.store_line(field)
		
	file.close()

func write_file_by_json(_filePass :String, _json):
	var file = File.new()
	if (file.open(_filePass, File.WRITE) == OK):
		file.store_string(_json)
	file.close()
	
func read_file_csv(_filePass :String) ->Array:
	var file = File.new()
	var lines :Array = []
	if (file.open(_filePass, File.READ, "utf-8") == OK):
		var line = file.get_csv_line() #读取一行csv数据
		print(line)
		#打开文件
#		while (!file.eof_reached()):
#			var line = file.get_csv_line() #读取一行csv数据
#			lines.append(line)
	else:
		print("打开失败")
		#打开失败
		
	file.close()
	return lines

func read_file_json_of_array(_file_pass :String) ->Array:
	var file = File.new()
	if (file.open(_file_pass, File.READ) ==OK):
		var json_data = file.get_as_text()
		file.close()
		
		var p = JSON.parse(json_data)
		if typeof(p.result) == TYPE_ARRAY:
			return p.result
		else:
			push_error(_file_pass)
			push_error("Unexpected results.")#意外的结果。
	else:
		print("打开失败", _file_pass)
		file.close()
	
	return []
	
func read_file_json_of_dic(_file_pass :String) ->Dictionary:
	var file = File.new()
	if (file.open(_file_pass, File.READ) ==OK):
		var json_data = file.get_as_text()
		file.close()
		
		var p = JSON.parse(json_data)
		if typeof(p.result) == TYPE_DICTIONARY:
			return p.result
		else:
			push_error(_file_pass)
			push_error("Unexpected results.")#意外的结果。
	else:
		print("打开失败", _file_pass)
		file.close()
	
	return {}
	
func create_file_json(_path):
	# 创建一个包含数据的字典
	var data = []
	
	# 转换字典为JSON格式的字符串
	var json_data = JSON.print(data)
	
	#检查目录是否存在
	var base_dir = _path.get_base_dir()
	var dir = Directory.new()
	if (!dir.file_exists(base_dir)):
		dir.make_dir(base_dir)
	
	# 保存JSON字符串到文件
	var file = File.new()
	
	# 检查文件是否存在
	if (!file.file_exists(_path)):
		if (file.open(_path, File.WRITE) == OK):
			file.store_string(json_data)
			file.close()
			print("JSON file created and written successfully!")
		else:
			print("Failed to open the JSON file for writing.")
			print(_path)
	else:
		print("文件已存在")
		print(_path)

func copy_data_json(_source_path, _target_path):
	var file = File.new()
	if (file.open(_source_path, File.READ) ==OK):
		var json_data = file.get_as_text()
		if (file.open(_target_path, File.WRITE) == OK):
			file.store_string(json_data)
	
		file.close()

func reset_json(_path):
	var data = []
	
	# 转换字典为JSON格式的字符串
	var json_data = JSON.print(data)
	
	# 保存JSON字符串到文件
	var file = File.new()
	
	# 检查文件是否存在
	if file.open(_path, File.WRITE) == OK:
		file.store_string(json_data)
		file.close()
		print("JSON file created and written successfully!")
	else:
		print("Failed to open the JSON file for writing.")
		
		
func get_file_name_by_path(_path, _file_extension, _condition) ->Array:
	var arr = []
	var dir = Directory.new()
	if dir.open(_path) == OK:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if dir.current_is_dir():
				pass
			else:
				if file_name.get_extension().to_lower() == _file_extension:
					if (_condition ==null or _condition):
						arr.append(file_name)
			file_name = dir.get_next()
	else:
		print("尝试访问路径时出错。", _path)
		
	return arr
	
func split_array_from_string(_str) ->Array:
	var return_arr = []
	_str = _str.replace("[", "").replace("]", "");  # 删除方括号
	var strArray = _str.split(",");  # 分割字符串
	
	for i in strArray:
		var num = int(i);  # 转换为整数类型
		return_arr.append(num);
		
	return return_arr

#合并json文件
func combine_json_files(_json_files):
	var json_data = {}
	var json_file = File.new()
	for json_name in _json_files:
		var path = TableManager.get_user_path_by_name(json_name)
		if (json_file.open(path, File.READ) == OK):
			var json_text = json_file.get_as_text()
			var data = JSON.parse(json_text).result
			json_data[json_name] = data
	json_data["versions"] = TableManager.user_config.get("versions")
	
	return json_data
#	if (json_file.open(_output_path, File.WRITE) == OK):
#		json_file.store_string(JSON.print(json_data, "\t"))
#		json_file.close()
#		print("JSON file created and written successfully!")
#		return true
#	else:
#		json_file.close()
#		printerr("Failed to open the JSON file for writing.")
#		return false

func separation_zip_file(_data):
	if (_data.size() == 0): return false

	#写入文件
	var file = File.new()
	for k in _data:
		var data_save_path = TableManager.get_user_path_by_name(k)
		if (data_save_path == null): continue
		if (file.open(data_save_path, File.WRITE) == OK):
			file.store_string(JSON.print(_data.get(k), "\t"))
		else:
			printerr("文件写入失败:" +k)
	file.close()
	return true

func load_file(filePath):
	var resource = ResourceLoader.load(filePath)
	if resource != null:
		# 文件加载成功
		if resource is Texture:
			# 如果是纹理文件
			var texture = resource as Texture
			# 在这里可以对纹理进行处理
			# ...
		elif resource is AudioStreamPlayer:
			# 如果是音频文件
			var audio = resource as AudioStreamPlayer
			# 在这里可以对音频进行处理
			# ...
		elif resource is Script:
			# 如果是脚本文件
			var script = resource as Script
			# 在这里可以对脚本进行处理
			# ...
		else:
			# 其他类型的文件
			print("File loaded successfully")
	else:
		# 文件加载失败
		print("Failed to load file")

signal _event_texture_load_over
signal _event_texture_custom_over  #图片自定义裁剪完成
#手机导入图片文件
func load_image_from_device(_path):
	if (_path == ""):
		emit_signal("_event_texture_load_over", null, "Please select a picture")
		return
	var error = ""
	var file = File.new()
	if file.file_exists(_path):
		var err = file.open(_path, File.READ)
		if err == OK:
			var length = file.get_len()
			var buffer = file.get_buffer(length)
			file.close()
			var image = Image.new()
			#判断要加载的图片格式
			var extension = _path.get_extension()
			if (extension == "png"):
				err = image.load_png_from_buffer(buffer)
			elif (extension == "jpg"):
				err = image.load_jpg_from_buffer(buffer)
			else:
				print("图片类型错误")
				emit_signal("_event_texture_load_over", null, "The file type is incorrect. Please select .png / .jpg format")
				return
			if err == OK:
				yield(get_tree(), "idle_frame")  #一定要， 不然会得到一个黑色图像
				image.convert(Image.FORMAT_RGBA8)  # 确保图像是正确的格式
				var texture = ImageTexture.new()
				texture.create_from_image(image, Texture.FLAG_FILTER | Texture.FLAG_REPEAT)
				emit_signal("_event_texture_load_over", texture, "success")
				return
			else:
				error = "Image parsing error"
		else:
			error = "File opening error"
	else:
		error = "file does not exist"
	emit_signal("_event_texture_load_over", null, error)

func load_image_from_base64(_base64):
	if (_base64 == ""):
		emit_signal("_event_texture_load_over", null, "Please select a picture")
		return
	var buffer = Marshalls.base64_to_raw(_base64)
	var image = Image.new()
	var err
	var error
	if buffer.size() >= 8 and buffer[0] == 0x89 and buffer[1] == 0x50 and buffer[2] == 0x4E and buffer[3] == 0x47:
		err = image.load_png_from_buffer(buffer)
	# 检查 JPEG 文件头
	elif buffer.size() >= 3 and buffer[0] == 0xFF and buffer[1] == 0xD8 and buffer[2] == 0xFF:
		err = image.load_jpg_from_buffer(buffer)
	else:
		print("图片类型错误")
		emit_signal("_event_texture_load_over", null, "The file type is incorrect. Please select .png / .jpg format")
		return
	if (err == OK):
		yield(get_tree(), "idle_frame")  #一定要， 不然会得到一个黑色图像
		image.convert(Image.FORMAT_RGBA8)  # 确保图像是正确的格式
		var texture = ImageTexture.new()
		texture.create_from_image(image, Texture.FLAG_FILTER | Texture.FLAG_REPEAT)
		emit_signal("_event_texture_load_over", texture, "success")
		return

	emit_signal("_event_texture_load_over", null, "Image parsing error" +String(err))

func serialized_texture(_texture):
	var image = _texture.get_data()
	var image_stream = image.save_png_to_buffer()
	return Marshalls.raw_to_base64(image_stream)

func serialized_texture_by_path(_texture_path: String):
	var image = Image.new()
	var err = image.load(_texture_path)
	if (err != OK):
		print("无法加载图片")
		return
	var image_stream = image.save_png_to_buffer()
	return Marshalls.raw_to_base64(image_stream)

func de_serialized_texture(_body):  
	#判断是路径还是图像数据
	if (typeof(_body) != TYPE_STRING): return
	if (_body == ""):
		print("texture is null")
		return
	if (_body.get_extension() !=""):
		return ResourceLoader.load(_body)

	var image_stream = Marshalls.base64_to_raw(_body)
	var image = Image.new()
	var error = image.load_png_from_buffer(image_stream)
	if (error != OK):
		printerr("Error load_png_from_buffer failed" +str(error))
		return null
#	# 创建ImageTexture对象并设置图像
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

enum _audio_type{
	mp3 = 1,
	wav = 2
}
signal _event_audio_load_over
func load_audio_from_device(_path):
	if (_path == ""):
		emit_signal("_event_audio_load_over", null, _audio_type.mp3, "Please select a audio")
		return
	var error = ""
	var file = File.new()
	if file.file_exists(_path):
		var err = file.open(_path, File.READ)
		if err == OK:
			var length = file.get_len()
			var buffer = file.get_buffer(length)
			file.close()
			var extension = _path.get_extension()
			print(extension)
			if (extension == "mp3"):
				var audio_stream = AudioStreamMP3.new()
				audio_stream.data = PoolByteArray(buffer)
				emit_signal("_event_audio_load_over", audio_stream, _audio_type.mp3, "success")
				return
#			elif (extension == "wav"):
#				var audio_stream = AudioStreamSample.new()
#				audio_stream.data = PoolByteArray(buffer)
#				emit_signal("_event_audio_load_over", audio_stream, _audio_type.wav, "success")
#				return
			else:
				emit_signal("_event_audio_load_over", null, _audio_type.mp3, "The file type is incorrect. Please select.mp3 format")
				return
		else:
			error = "File opening error"
	else:
		error = "file does not exist"
	emit_signal("_event_audio_load_over", null, _audio_type.mp3, error)

func load_audio_from_base64(_base64):
	if (_base64 == ""):
		emit_signal("_event_audio_load_over", null, _audio_type.mp3, "Please select a audio")
		return
	var buffer = Marshalls.base64_to_raw(_base64)
	 # 检查是否是 ID3 标签
	if buffer.size() >= 3 and buffer[0] == 0x49 and buffer[1] == 0x44 and buffer[2] == 0x33:
		var audio_stream = AudioStreamMP3.new()
		audio_stream.data = PoolByteArray(buffer)
		emit_signal("_event_audio_load_over", audio_stream, _audio_type.mp3, "success")
		return
	else:
		emit_signal("_event_audio_load_over", null, _audio_type.mp3, "The file type is incorrect. Please select.mp3 format")
		return

func serialized_audio(_audio_stream):
	return Marshalls.raw_to_base64(_audio_stream)
func de_serialized_audio(_body):  
	#判断是路径还是音频数据
	if (typeof(_body) != TYPE_STRING): return
	if (_body == ""):
		print("audio is null")
		return
	if (_body.get_extension() !=""):
		return ResourceLoader.load(_body)
	
	var audio_stream = Marshalls.base64_to_raw(_body)
#	write_file_by_json("res://Res/hii.mp3", audio_stream)
#	return ResourceLoader.load("res://Res/hii.mp3")
	var audio
	if (GameSetting.bg_music_type == _audio_type.mp3):
		audio = AudioStreamMP3.new()
	elif (GameSetting.bg_music_type == _audio_type.wav):
		audio = AudioStreamSample.new()
	
	audio.data = audio_stream
	return audio

func generate_uuid() -> String:
	var rng = RandomNumberGenerator.new()
	rng.randomize()  # 随机化生成器

	var bytes = []
	for i in range(16):
		bytes.append(int(rng.randf_range(0, 256)))  # 生成 16 个随机字节并转换为整数

	# 将字节格式化为 UUID 字符串
	var uuid = ""
	uuid += String("%02x%02x%02x%02x" % [bytes[0], bytes[1], bytes[2], bytes[3]]) + "-"
	uuid += String("%02x%02x" % [bytes[4], bytes[5]]) + "-"
	uuid += String("%02x%02x" % [((bytes[6] & 0x3f) | 0x80), bytes[7]]) + "-"
	uuid += String("%02x%02x" % [bytes[8], bytes[9]]) + String("%02x%02x%02x%02x%02x%02x" % [bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]])

	return uuid
