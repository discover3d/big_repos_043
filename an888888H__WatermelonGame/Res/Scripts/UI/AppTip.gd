extends TextureRect

func _ready():
	init_connect()
	win_show()

func init_connect():
	self.get_node("bg/Quit").connect("button_down", self, "on_quit_game")
#	self.get_node("bg/AnotherGames").connect("button_down", self, "on_another_game")
#	self.get_node("bg/SimilarGames").connect("button_down", self, "on_similar_game")
	self.get_node("bg/Restart").connect("button_down", self, "on_restart_game")

var app_scene = "res://Scenes/App.tscn"
func on_quit_game():
	HtmlPluginManager.quit_game()
#	SceneManager.emit_signal("_event_reload_scene")
#	SceneManager.scene_skip(app_scene, null, SceneManager._current_game_state.ui)

#func on_another_game():
#	var current_scene_id = SceneManager.record_current_scene_data.get("index")
#	var next_game_info = AppData.get_next_game(current_scene_id)
#	var next_game_type = next_game_info.get("type")
#	var game_scene_path = SceneManager.gsnake_scene
#	var game_size = SceneManager._game_size.landscape_screen
#
#	if (next_game_type == AppData._game_type.gsnake):
#		game_scene_path = SceneManager.gsnake_scene
#		game_size = SceneManager._game_size.landscape_screen
#	elif (next_game_type == AppData._game_type.sbwatermelon):
#		game_scene_path = SceneManager.sbwatermelon_scene
#		game_size = SceneManager._game_size.portrait_screen
#	elif (next_game_type == AppData._game_type.tblocks):
#		game_scene_path = SceneManager.tblocks_scene
#		game_size = SceneManager._game_size.portrait_screen
#
#	var ui_parent
#	var current_scene_type = SceneManager.record_current_scene_data.get("type")
#	if (current_scene_type == AppData._game_type.gsnake):
#		ui_parent = self.get_tree().root.get_node("Node2D/CanvasLayer")
#	elif (current_scene_type == AppData._game_type.sbwatermelon):
#		ui_parent = self.get_tree().root.get_node("Node2D/CanvasLayer2")
#	var game_loading = ResourceLoader.load(game_loading_path).instance()
#	ui_parent.add_child(game_loading)
#	yield(get_tree().create_timer(0.1), "timeout")
#	SceneManager.scene_skip(game_scene_path, next_game_info, SceneManager._current_game_state.game, game_size)
#
#var game_loading_path = "res://Src/App/Prefabs/Loading.tscn"
#func on_similar_game():
#	var current_scene_id = SceneManager.record_current_scene_data.get("index")
#	var current_game_type = SceneManager.record_current_scene_data.get("type")
#	var next_similar_game_info = AppData.get_next_similar_game(current_scene_id, current_game_type)
#	var next_game_type = next_similar_game_info.get("type")
#	var game_scene_path = SceneManager.gsnake_scene
#	var game_size = SceneManager._game_size.landscape_screen
#	var ui_parent
#	if (next_game_type == AppData._game_type.gsnake):
#		game_scene_path = SceneManager.gsnake_scene
#		game_size = SceneManager._game_size.landscape_screen
#		ui_parent = self.get_tree().root.get_node("Node2D/CanvasLayer")
#	elif (next_game_type == AppData._game_type.sbwatermelon):
#		game_scene_path = SceneManager.sbwatermelon_scene
#		game_size = SceneManager._game_size.portrait_screen
#		ui_parent = self.get_tree().root.get_node("Node2D/CanvasLayer2")
#	elif (next_game_type == AppData._game_type.tblocks):
#		game_scene_path = SceneManager.tblocks_scene
#		game_size = SceneManager._game_size.portrait_screen
#
#	var game_loading = ResourceLoader.load(game_loading_path).instance()
#	ui_parent.add_child(game_loading)
#	yield(get_tree().create_timer(0.1), "timeout")
#	SceneManager.scene_skip(game_scene_path, next_similar_game_info, SceneManager._current_game_state.game, game_size)
	

func on_restart_game():
	_reload_scene()
	GlobalSetting.game_start()

func _reload_scene():
	SceneManager.reload_scene(SceneManager._current_game_state.game)

enum _game_state{
	win,
	lose,
	pause
}
var game_state
func set_game_state(_state):
	game_state = _state

func win_show():
	if (game_state == _game_state.win):
		self.get_node("bg/Win").visible = true
	elif (game_state == _game_state.lose):
		self.get_node("bg/Lose").visible = true
	elif (game_state == _game_state.pause):
		self.get_node("bg/Label").visible = true

