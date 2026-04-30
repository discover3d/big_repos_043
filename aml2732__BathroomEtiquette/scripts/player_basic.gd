extends Area2D
# you're reading this: https://docs.godotengine.org/en/stable/getting_started/first_2d_game/03.coding_the_player.html

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

func round_to_dec(num, digit):
	return round(num * pow(10.0, digit)) / pow(10.0, digit)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if ! $Timer.is_stopped():
		$TimeRemaining.text = str(round_to_dec($Timer.time_left, 2))
	pass
