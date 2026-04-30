extends Node

var score_label
var target_label

func _ready():
	score_label = self.get_node("ScorePanel/ScoreLabel")
	GameSetting.connect("_event_score_changed", self, "on_score_changed")
	target_label = self.get_node("TargetScorePanel/ScoreBg/ScoreLabel")
	target_label.text = str(GameSetting.winning_score)
	if (!GameSetting.winning_condition_enable): self.get_node("TargetScorePanel").visible = false

var current_score = 0
func on_score_changed(_score):
	current_score +=_score
	score_label.text = str(current_score)
	if (!GameSetting.winning_condition_enable): return
	if (GameSetting.winning_score ==0): return
	if (current_score>= GameSetting.winning_score):
		print("游戏结束")
		GameManager.emit_signal("_event_game_over", "You Won!")
