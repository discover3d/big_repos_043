extends Node

func _ready():
	if (GameSetting.create_game): return
	if (!GameSetting.is_popped_game_rating): return
	init_connect()

var is_confirm = false

var call_word_label: Label
var score_control: Control
var expression: Control
var confirm_btn: TextureButton
var prompts
func init_connect():
	call_word_label = self.get_node("BG/CallWord")
	score_control = self.get_node("BG/Score")
	expression = self.get_node("BG/Score/Expression")
	confirm_btn = self.get_node("BG/Confirm")
	confirm_btn.connect("button_down", self, "on_confirm")
	self.get_node("BG/Score/S1").connect("button_down", self, "on_selected_score", [1])
	self.get_node("BG/Score/S2").connect("button_down", self, "on_selected_score", [2])
	self.get_node("BG/Score/S3").connect("button_down", self, "on_selected_score", [3])
	self.get_node("BG/Score/S4").connect("button_down", self, "on_selected_score", [4])
	self.get_node("BG/Score/S5").connect("button_down", self, "on_selected_score", [5])
	
	GameManager.connect("_event_game_over", self, "on_game_over")

var score = 0

func on_selected_score(_score):
	if (is_confirm): return
	score = _score
	show_score(_score)
	show_expression(_score)
	show_call_word_label(_score)

func show_score(_score):
	var score_child = score_control.get_children()
	score_child.remove(score_control.get_child_count() -1)
	var index = 1
	for k in score_child:
		if (index <=_score):
			k.get_node("Selected").visible = true
		else:
			k.get_node("Selected").visible = false
		index +=1

func show_expression(_score):
	var expression_child_count = expression.get_child_count()
	for k in expression_child_count:
		if (k == _score -1):
			expression.get_child(k).visible = true
		else:
			expression.get_child(k).visible = false

func show_call_word_label(_score):
	var call_word = ""
	if (_score == 1):
		call_word = "Super easy"
	elif (_score == 2):
		call_word = "Easy"
	elif (_score == 3):
		call_word = "Just right"
	elif (_score == 4):
		call_word = "Hard"
	elif (_score == 5):
		call_word = "Impossible"
	call_word_label.text = call_word +", helps others!"

func on_confirm():
	if (score == 0): return
	GameSetting.is_popped_game_rating = false
	is_confirm = true
	confirm_btn.visible = false
	self.get_node("BG/Prompts").visible = true
	var send_data = {
		"gid": GameSetting.game_code,
		"difficulty": score *20
	}
	NetworkUtility.send_game_difficulty_statistics(send_data)
	
func on_game_over(_state):
	self.visible = true
	self.raise()
