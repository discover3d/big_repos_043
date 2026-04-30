extends Node

func _init():
	GameSetting.game_ui = self
	GameManager.connect("_event_game_over", self, "on_game_over")

func change_next_fruit(_texture):
	self.get_node("NextPanel/Fruit").texture = _texture

var timer = 0
func _process(delta):
	if (GameSetting.create_game): return
	if (GlobalSetting.game_is_pause()): return
	timer += delta

func on_game_over(_game_outcome):
	pass
	if (_game_outcome == "You Won!"):
		print("victory")
		if (!GameSetting.create_game):
			send_play_game_statistics(true)
	elif (_game_outcome == "Lose"):
		print("be defeated")
		if (!GameSetting.create_game):
			send_play_game_statistics(false)

func send_play_game_statistics(_is_game_passed):
	var send_info = {
		"gid" : GameSetting.game_code,
		"seconds" : int(timer),
		"is_game_passed" : _is_game_passed,
	}
	NetworkUtility.send_play_game_statistics(send_info)
