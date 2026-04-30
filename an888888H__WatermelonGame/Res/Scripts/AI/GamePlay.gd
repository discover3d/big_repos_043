extends VBoxContainer

var playbtn

func _ready():
	playbtn = self.get_node("NinePatchRect/Play")
	playbtn.connect("button_down", self, "_on_play")
	
func _on_play():
	SceneManager.scene_skip("res://Scenes/GameScene.tscn", SceneManager._current_game_state.game)


