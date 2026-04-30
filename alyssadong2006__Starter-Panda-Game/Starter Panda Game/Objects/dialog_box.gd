extends Control

@onready var player_chat_log = $Body_NinePatchRect/MarginContainer/Body_Label/RichTextLabel

func _ready() -> void:
	player_chat_log.bbcode_text = "hi"

