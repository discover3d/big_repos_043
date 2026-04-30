extends Weapon

@export var animation_player : AnimationPlayer
@export var cooldown_timer : Timer
@export var hitstop_timer : Timer
@export var attack_level_cooldown_timer : Timer
@export var hurtbox : Area3D
@onready var hand_parent = get_parent()

@export var audio_player : AudioStreamPlayer3D
@export var damage = 18
@export var stamina_usage = 14

@export var hit_sound:AudioStream
@export var slash_sound:AudioStream

var can_use : bool = true
var attack_level = 1
var push_forward_value = 10

var is_blocking = false

var is_slow = false

func _ready() -> void:
	equip()
	hurtbox.monitoring = false
	equipped = false
	animation_player.play("idle")
	cooldown_timer.timeout.connect(_cooldown_timer_timeout)
	attack_level_cooldown_timer.timeout.connect(_attack_level_cooldown_timer_timeout)
	hurtbox.body_entered.connect(_on_hurtbox_body_entered)
	hitstop_timer.timeout.connect(_on_hitstop_timer)

func _physics_process(delta) -> void:
	
	if equipped:
		show()
		if Input.is_action_just_pressed("use1") && hand_parent.player.is_blocking == false:
			use1()
		elif Input.is_action_pressed("use2"):
			if hand_parent.player.is_blocking == false:
				block()
			
		elif Input.is_action_just_released("use2"):
			unblock()
			
	elif !equipped:
		hide()

func use1() -> void:
	if can_use == true && hand_parent.stamina.stamina >= 1:
		hand_parent.stamina.damage(stamina_usage)
		can_use = false
		
		attack()
		attack_level += 1
		attack_level_cooldown_timer.start()
		cooldown_timer.start()

func attack() -> void:
	audio_player.stream = slash_sound
	audio_player.play()
	var animation
	match attack_level:
		1:
			animation = "attack1"
		2:
			animation = "attack2"
		3:
			animation = "attack3"
		_:
			attack_level = 1
			animation = "attack1"
			
	play_animation(animation)

func play_animation(animation) -> void:
	if animation_player.is_playing() == true:
		animation_player.stop()
		animation_player.play(animation)
	else:
		animation_player.play(animation)

func block():
	turn_off_area()
	animation_player.play("block")
	hand_parent.player.is_blocking = true
	hand_parent.player.is_parry = true
	hand_parent.parry_timer.start()

func unblock():
	animation_player.play("unblock")
	hand_parent.player.is_blocking = false

func equip() -> void:
	animation_player.play("equip")
	equipped = true
	show()
	
func remove() -> void:
	equipped = false
	hide()

func _cooldown_timer_timeout():
	can_use = true

func _attack_level_cooldown_timer_timeout():
	attack_level = 1

func turn_on_area():
	hurtbox.monitoring = true
	
func turn_off_area():
	hurtbox.monitoring = false

func _on_hurtbox_body_entered(body):
	if body.get_node("Health") != null:
		audio_player.stream = hit_sound
		audio_player.play()
		animation_player.pause()
		hitstop_timer.start()
		body.get_node("Health").hurt(30)

func _on_hitstop_timer():
	animation_player.play()
