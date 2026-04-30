extends Node

var album_plugin_name = "AlbumPlugin"
var album_plugin_ios_name = "GodotPlugin_Ios"
var album_plugin = null
func get_album_plugin():
	if (album_plugin != null):
		return album_plugin
	if (Engine.has_singleton(album_plugin_name)):
		album_plugin = Engine.get_singleton(album_plugin_name)
		album_plugin.connect("photo_picked", self, "on_photo_picked")  #吊起相册选择图片后的回调
		album_plugin.connect("text_copied", self, "on_text_copied") #手机剪切板回调
		album_plugin.connect("file_picker", self, "on_file_picker") #吊起文件管理
		return album_plugin
func get_album_plugin_ios():
	if (album_plugin != null):
		return album_plugin
	print(Engine.has_singleton(album_plugin_ios_name))
	if (Engine.has_singleton(album_plugin_ios_name)):
		album_plugin = Engine.get_singleton(album_plugin_ios_name)
		album_plugin.connect("image_picked", self, "on_image_picked") #ios直接获取到图片回调
		album_plugin.connect("clipboard", self, "on_text_copied") #获取ios剪切板文字回调
		album_plugin.connect("send_str", self, "on_send_str")
		album_plugin.connect("file_path", self, "on_file_picker") #获取音频文件路径
		return album_plugin

func open_gallery():
	#吊起android 相册
	var album = get_album_plugin()
	if (album != null):
		album.openGallery()

func on_photo_picked(_image_path: String):
	FileUtility.load_image_from_device(_image_path)

#android剪切板
func copy_text_to_clipboard(_text):
	var album = get_album_plugin()
	if (album != null):
		album.copyTextToClipboard(_text)
func copy_clipboard_to_text():
	var album = get_album_plugin()
	if (album != null):
		album.copyClipboardToText()
signal _event_text_copied
func on_text_copied(_text: String):
	print("_______copied")
	print("_text")
	self.emit_signal("_event_text_copied", _text)

#手机文件管理
func open_file_manager():
	var album = get_album_plugin()
	if (album != null):
		album.openFileManager()
func on_file_picker(_path: String):
	print(_path)
	FileUtility.load_audio_from_device(_path)


#IOS
func open_gallery_ios():
	#吊起ios相册
	var album = get_album_plugin_ios()
	if (album != null):
		album.open_photo_album()
func on_image_picked(_image):
	var texture = ImageTexture.new()
	texture.create_from_image(_image, Texture.FLAG_FILTER | Texture.FLAG_REPEAT)
	FileUtility.emit_signal("_event_texture_load_over", texture, "success")
#ios剪切板
func copy_text_to_clipboard_ios(_text):
	var album = get_album_plugin_ios()
	if (album != null):
		album.copy_text_to_clipboard(_text)
func copy_clipboard_to_text_ios():
	var album = get_album_plugin_ios()
	if (album != null):
		print("copy_clipboard_to_text_ios")
		album.get_clipboard_text()
func open_file_manager_ios():
	var album = get_album_plugin_ios()
	if (album != null):
		print("open_file_manager")
		album.open_file_manager()
func on_file_path_picked(_path):
	print("_____接收音频文件路径")
	print(_path)

func on_send_str(_str):
	print("_______ 接收")
	print(_str)


