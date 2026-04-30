extends Node

var warning_line
var game_over_line
var game_over_tips_line
var bg_texture_rect

func _ready():
	warning_line = self.get_node("WarningLine")
	warning_line.position.y = GameSetting.death_line
	game_over_line = self.get_node("WarningLine/GameOverLine")
	game_over_tips_line = self.get_node("WarningLine/GameOverTipsLine")
	warning_line.connect("body_entered", self, "on_body_entered_warning")
	warning_line.connect("body_exited", self, "on_body_exited_warning")
	game_over_line.connect("body_entered", self, "on_body_entered_game_over")
	game_over_line.connect("body_exited", self, "on_body_exited_game_over")
	init_bg()

func init_bg():
	bg_texture_rect = self.get_node("Bg/Bg")
	bg_texture_rect.texture = ResourceManager.load("bg", GameSetting.bg)

var enter_warning_line_body = {}
func on_body_entered_warning(_body):
	if (!enter_warning_line_body.has(_body)):
		enter_warning_line_body[_body] = 1
func on_body_exited_warning(_body):
	enter_warning_line_body.erase(_body)
var enter_game_over_line_body = {}
func on_body_entered_game_over(_body):
	if (!enter_game_over_line_body.has(_body)):
		enter_game_over_line_body[_body] = 1
func on_body_exited_game_over(_body):
	enter_game_over_line_body.erase(_body)

var warning_line_timer = 0
var warning_line_time = 1
var game_over_line_timer = 0
var game_over_line_time = 3
var is_show_game_over_tips_line = true
var game_over_tips_line_timer = 0
var game_over_tips_line_time = 0.5
var is_flicker = false
func _process(delta):
	if (GlobalSetting.game_is_pause()): return
	if (enter_warning_line_body.size() >0):
		warning_line_timer +=delta
		if (warning_line_timer >=warning_line_time):
			is_flicker = true
#			is_show_game_over_tips_line = true
	else:
		warning_line_timer = 0
		game_over_line_timer =0
		is_flicker = false
#		is_show_game_over_tips_line = false
		game_over_tips_line.visible = false

#	if (is_show_game_over_tips_line):
	if (is_flicker):
		game_over_tips_line_timer +=delta
		if (game_over_tips_line_timer >=game_over_tips_line_time):
			game_over_tips_line_timer =0
			game_over_tips_line.visible = !game_over_tips_line.visible
	else:
		game_over_tips_line.visible = true

	if (enter_game_over_line_body.size() >0):
		game_over_line_timer +=delta
		if (game_over_line_timer >=game_over_line_time):
			print("游戏结束")
			GameManager.emit_signal("_event_game_over", "Lose")
	else:
		game_over_line_timer = 0

