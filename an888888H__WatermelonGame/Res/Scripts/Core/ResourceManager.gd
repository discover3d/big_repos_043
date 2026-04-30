extends Node

#用字符串(资源类别和类型拼接)当key  #当前资源只有texture
var resource_cache = {}
func load(_key, _path):  #如果没有key 在进行_path加载
	if (resource_cache.has(_key)):
		return resource_cache.get(_key)
	var texture = FileUtility.de_serialized_texture(_path)
	save(texture, _key)
	return texture
func load_audio(_key, _path):
	if (resource_cache.has(_key)):
		return resource_cache.get(_key)
	var audio_steam = FileUtility.de_serialized_audio(_path)
	save(audio_steam, _key)
	return audio_steam
func save(_texture, _message):   #message是key
	resource_cache[_message] = _texture
func remove_cache():
	resource_cache.clear()

