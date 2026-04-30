extends Control


# Called when the node enters the scene tree for the first time.
func _ready():
	$BackButton.connect("pressed", back_button_pressed)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func back_button_pressed():
	get_tree().change_scene_to_file("res://scenes/title_menu.tscn")
