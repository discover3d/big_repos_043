extends RigidBody2D

var info
var game_control

func init():
	init_appearance()

func init_appearance():
	self.get_node("Sprite").scale = Vector2(info.size, info.size)
	self.get_node("CollisionShape2D").scale = Vector2(info.size, info.size)
	self.get_node("Sprite/TextureRect").texture = ResourceManager.load(info.name, info.pic)
