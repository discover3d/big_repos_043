extends Area3D

var food_value: float = 100


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		body.eat(food_value)
