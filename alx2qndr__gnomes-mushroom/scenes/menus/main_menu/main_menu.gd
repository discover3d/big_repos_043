extends Node3D

@onready var title: Label = $CanvasLayer/Control/MarginContainer/VBoxContainer/Title
@onready var game_name: Label = $CanvasLayer/Control/MarginContainer/VBoxContainer/GameName
@onready var version: Label = $CanvasLayer/Control/VBoxContainer/Version

@onready var play: Button = $CanvasLayer/Control/MarginContainer/VBoxContainer/VBoxContainer/Play
@onready var options: Button = $CanvasLayer/Control/MarginContainer/VBoxContainer/VBoxContainer/Options
@onready var exit: Button = $CanvasLayer/Control/MarginContainer/VBoxContainer/VBoxContainer/Exit

@onready var world_environment: WorldEnvironment = $World/WorldEnvironment

@onready var camera_marker: Marker3D = $World/CameraMarker
@onready var camera: Camera3D = $World/CameraMarker/Camera

var look_around_sensitivity: float = 0.00005

var camera_rotation_speed: float = 0.1
var camera_max_x_angle: float = 45

var headbob_time: float = 0.0
var headbob_frequency: float = 1.0
var headbob_move_amount: float = 0.05

@export var camera_rotation_direction: Array[Vector3]
var camera_random_rotation_direction: Vector3

@export var title_text: Array[String]
var title_random_text: String


func _ready() -> void:
	handle_button_connect_signals()
	handle_button_sounds([play, options, exit])

	camera_random_rotation_direction = camera_rotation_direction.pick_random()
	title_random_text = title_text.pick_random()

	title.text = str(title_random_text)
	version.text = str("Version ", ProjectSettings.get_setting("application/config/version"))


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		camera.rotate_x(-event.relative.y * look_around_sensitivity)
		camera_marker.rotate_y(-event.relative.x * look_around_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-camera_max_x_angle), deg_to_rad(camera_max_x_angle))


func _physics_process(delta: float) -> void:
	camera_marker.rotate_x((camera_rotation_speed * camera_random_rotation_direction.z) * delta)
	camera_marker.rotate_y((camera_rotation_speed * camera_random_rotation_direction.y) * delta)
	camera_marker.rotate_z((camera_rotation_speed * camera_random_rotation_direction.z) * delta)

	headbob_time += delta
	camera.position.y = sin(headbob_time * headbob_frequency) * headbob_move_amount


func handle_button_sounds(button: Array[Button]) -> void:
	for i in button.size():
		button[i].mouse_entered.connect(func(): GlobalAudioStreamPlayers.button_mouse_entered_sound.play())
		button[i].button_down.connect(func(): GlobalAudioStreamPlayers.button_down_sound.play())


func handle_button_connect_signals() -> void:
	play.button_up.connect(func(): play_button_up())
	options.button_up.connect(func(): options_button_up())
	exit.button_up.connect(func(): exit_button_up())


func play_button_up() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().change_scene_to_file("res://scenes/levels/level_1.tscn")


func options_button_up() -> void:
	get_tree().reload_current_scene()


func exit_button_up() -> void:
	get_tree().quit()
