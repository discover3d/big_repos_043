extends Node

enum _current_game_state{
	ui,
	game
}

const game_main_scene_path = "res://Scenes/GameScene.tscn"

signal _event_scene_skip

func _ready():
	pass
#	OS.set_window_size(Vector2(1920, 1080))
#	self.get_tree().set_screen_stretch( SceneTree.STRETCH_MODE_VIEWPORT, SceneTree.STRETCH_ASPECT_KEEP, Vector2(1920, 1080))

var current_game_state = _current_game_state.ui

func scene_skip(_scene_path, _game_type):
#	if (_game_type == _current_game_state.ui):
#		OS.set_window_size(Vector2(1080, 1920))
#		self.get_tree().set_screen_stretch(SceneTree.STRETCH_MODE_VIEWPORT, SceneTree.STRETCH_ASPECT_KEEP, Vector2(1080, 1920))
#		OS.set_screen_orientation(OS.SCREEN_ORIENTATION_PORTRAIT)
#	elif (_game_type == _current_game_state.game):
#		GlobalSetting.set_game_state(GlobalSetting._game_state.play)
#		OS.set_window_size(Vector2(1920, 1080))
#		self.get_tree().set_screen_stretch(SceneTree.STRETCH_MODE_VIEWPORT, SceneTree.STRETCH_ASPECT_KEEP, Vector2(1920, 1080))
#		OS.set_screen_orientation(OS.SCREEN_ORIENTATION_LANDSCAPE)
	if(_game_type == _current_game_state.game):
		GlobalSetting.set_game_state(GlobalSetting._game_state.play)

	emit_signal("_event_scene_skip", _game_type)
	current_game_state = _game_type
	get_tree().change_scene(_scene_path)

func reload_scene(_game_type):
	# 获取当前活动场景
	var current_scene = get_tree().current_scene
	if current_scene:
		# 获取当前场景的路径
		var scene_path = current_scene.filename
		# 切换到新场景
		get_tree().change_scene(scene_path)
		SceneManager.emit_signal("_event_scene_skip", _game_type)
