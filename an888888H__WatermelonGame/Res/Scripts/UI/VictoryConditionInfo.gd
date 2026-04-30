extends Panel

var info = {}
var coditon_input

func init():
	coditon_input = self.get_node("NinePatchRect/CoditonInput")
	coditon_input.text = info.get("Key")
	if (info.get("CustomKey") != ""):
		coditon_input.text = info.get("CustomKey")
	
	if (!coditon_input.is_connected("focus_exited", self, "on_coditon_focus_exited")):
		coditon_input.connect("focus_exited", self, "on_coditon_focus_exited")

	var texture = self.get_node("TextureRect")
	var pic_path = info.get("PicPath")
	texture.texture = FileUtility.de_serialized_texture(pic_path)

func on_coditon_focus_exited():
	if (coditon_input.text == info.get("Key")): return
	info["CustomKey"] = coditon_input.text
	GoldInfoManager.refresh_son_custom_key(info)


