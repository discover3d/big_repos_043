class_name NetworkRequestUpload extends Node

var request_timer = 180

func init():
	pass

func upload(_content):
	upload_content(_content)

func upload_content(_content):
	if (!NetworkUtility.request_again_is_can()): return
	NetworkUtility.set_request_timer(request_timer)
	var body = build_upload_body(_content)
	var headers = build_upload_headers()
	var url = build_upload_url()
	NetworkUtility.set_last_request_type(NetworkUtility._request_type.upload)
	NetworkUtility.start_post_request_raw(headers, body, url)

var form_data_length = 0
var boundary = "----WebKitFormBoundary08vL0SeupmiJoQDo"
func build_upload_body(_content) -> PoolByteArray:
	var datalist = []
	var content = """{
		"device-id": "C2ACB526-2E06-42D1-B2D1-73CDB94857AD",
		"meta-data": {},
		"game-file": %s
		}
		""" % JSON.print(_content)
	var genre = NetworkConfig.game_genre
	var fields = {
		"genre": genre,
		"content": content,
	}
	if (GameSetting.game_code != ""):
		fields["gid"] = GameSetting.game_code
	for k in fields:
		datalist.append_array(("--" +boundary +"\r\n").to_utf8())
		datalist.append_array(("Content-Disposition: form-data; name=\"%s\"\r\n\r\n" % k).to_utf8())
		datalist.append_array(fields[k].to_utf8())
		datalist.append_array(("\r\n").to_utf8())
	
	# thumbnail
	var thumbnail_path = "res://Res/Images/Icon/1.png"
	var thumbnail_content = ""
	var content_type = "image/png"
	var file = File.new()
	if (file.open(thumbnail_path, File.READ) ==OK):
		thumbnail_content = file.get_buffer(file.get_len())
		file.close()
	var files = {
		"thumbnail": {
			"content_type": content_type,
			"filename": thumbnail_path.get_file(),
			"data": thumbnail_content
		}
	}
	for k in files:
		datalist.append_array(("--" +boundary +"\r\n").to_utf8())
		datalist.append_array((("Content-Disposition: form-data; name=\"%s\""%k) +"; filename=\"%s\"\r\n"%files[k]["filename"]).to_utf8())
		datalist.append_array(("Content-Type: %s\r\n\r\n" %files[k]["content_type"]).to_utf8())
		datalist.append_array(files[k]["data"])
		datalist.append_array(("\r\n").to_utf8())

	# 表单结束标志
	datalist.append_array(("--%s--\r\n" % boundary).to_utf8())
	return datalist

func build_upload_url() -> String:
	var base_url
	if (GameSetting.is_connect_dev_server()):
		if (GameSetting.game_code == ""):
			base_url = NetworkConfig.url_create_dev_list[0]
		else:
			base_url = NetworkConfig.url_upload_dev_list[0]
	elif (GameSetting.is_connect_prod_server()):  #先不考虑正式服
		if (GameSetting.game_code == ""):
			base_url = NetworkConfig.url_create_prod_list[0]
		else:
			base_url = NetworkConfig.url_upload_prod_list[0]
	var url = base_url
	return url

func build_upload_headers():
	return [
		"accept: application/json",
		"Authorization: Bearer " + NetworkConfig.request_token,
#		"Content-Length:" +str(form_data_length),
		"Content-Type:multipart/form-data; boundary=" +boundary,
		"token:" +GameSetting.user_token,
	]

func response(_data):
	print(_data)
	var parsed_data = parse_json_data(_data)
	
	if (GameSetting.game_code != ""):
		var message = parsed_data.get("message")
		NetworkUtility.emit_signal("_event_upload_response", "update", message)
	else:
		var gid = parsed_data.get("result").get("gid")
		if (gid != ""):
			GameSetting.game_code = gid
			NetworkUtility.emit_signal("_event_upload_response", "OK", gid)
		else:
			NetworkUtility.emit_signal("_event_upload_response", "failed", null)

func parse_json_data(_json) ->Dictionary:
	var json_parse_result = JSON.parse(_json)
	var parse_result = json_parse_result.result
	return parse_result

