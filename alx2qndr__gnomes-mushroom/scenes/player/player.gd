extends CharacterBody3D

@onready var head: Marker3D = $Head
@onready var camera: Camera3D = $Head/Camera
@onready var coyot_timer: Timer = $CoyotTimer

var walk_speed: float = 9.0
var run_speed: float = 11.0

var acceleration: float = 12.0
var friction: float = 14.0

var jump_velocity: float = 6.0
var jump_is_posible: bool = false

var head_max_x_angle: float = 90

var headbob_time: float = 0.0
var headbob_frequency: float = 1.5
var headbob_move_amount: float = 0.075

var default_fov: float = 0.0
var run_fov: float = 115

var direction: Vector3 = Vector3()

var satiety: float = 200.0
var hunger_power: float = 10.0


func eat(food_value: float) -> void:
	satiety += food_value

func hunger(delta: float) -> void:
	satiety -= hunger_power * delta


func get_move_speed() -> float:
	return run_speed if Input.is_action_pressed("run") else walk_speed


func get_current_fov() -> float:
	return run_fov if get_move_speed() == run_speed else default_fov


func get_environment() -> Environment:
	return get_parent().get_node("WorldEnvironment").get_environment()


func handle_ground_physics(delta: float) -> void:
	jump_is_posible = true

	if direction:
		velocity.x = lerp(velocity.x, direction.x * get_move_speed(), acceleration * delta)
		velocity.z = lerp(velocity.z, direction.z * get_move_speed(), acceleration * delta)
	else:
		velocity.x = lerp(velocity.x, 0.0, friction * delta)
		velocity.z = lerp(velocity.z, 0.0, friction * delta)


func handle_air_physics(delta: float) -> void:
	velocity += get_gravity() * delta

	if direction:
		velocity.x = lerp(velocity.x, direction.x * get_move_speed(), acceleration * delta)
		velocity.z = lerp(velocity.z, direction.z * get_move_speed(), acceleration * delta)

	coyot_timer.start()


func headbob_effect(delta: float) -> void:
	headbob_time += delta * velocity.length()

	camera.transform.origin.x = headbob_move_amount - cos(headbob_time * headbob_frequency * 0.5) * headbob_move_amount
	camera.transform.origin.y = sin(headbob_time * headbob_frequency) * headbob_move_amount


func _ready() -> void:
	default_fov = camera.fov


func _input(event: InputEvent) -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			head.rotate_x(-event.relative.y * GlobalGameSettings.mouse_sensitivity)
			rotate_y(-event.relative.x * GlobalGameSettings.mouse_sensitivity)
			head.rotation.x = clamp(head.rotation.x, deg_to_rad(-head_max_x_angle), deg_to_rad(head_max_x_angle))

	if event is InputEventKey:
		if event.is_action_pressed("emergency_reload_current_scene"):
			get_tree().reload_current_scene()


func _process(_delta: float) -> void:
	if satiety < 100.0:
		get_environment().adjustment_brightness = satiety / 100.0


func _physics_process(delta: float) -> void:
	var input_direction = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	direction = (transform.basis * Vector3(input_direction.x, 0, input_direction.y)).normalized()

	if is_on_floor():
		handle_ground_physics(delta)
		if velocity.length():
			camera.fov = lerp(camera.fov, get_current_fov(), velocity.length() / 2 * delta)
			headbob_effect(delta)
	else:
		handle_air_physics(delta)

	if Input.is_action_just_pressed("jump") and jump_is_posible == true:
		velocity.y = jump_velocity
		jump_is_posible = false

	move_and_slide()
	hunger(delta)


func _on_coyot_timer_timeout() -> void:
	jump_is_posible = false
