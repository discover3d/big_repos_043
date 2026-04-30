extends Button

var res_path = ""
var res_name = ""
var change_type
var select_pic_panel
var is_null = false

func _on_selected_button():
	if (is_null):
		select_pic_panel.show_conversation("", "", change_type)
		return
	select_pic_panel.show_conversation(res_path, res_name, change_type)









