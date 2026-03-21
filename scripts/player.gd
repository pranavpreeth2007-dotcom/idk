extends CharacterBody3D

@export var move_speed := 6.0
@export var sprint_speed := 10.0
@export var jump_velocity := 6.5
@export var acceleration := 8.0
@export var mouse_sensitivity := 0.003
@export var max_health := 100.0
@export var attack_damage := 10.0
@export var attack_cooldown := 0.6
@export var config_path := "res://config/player_config.json"

@onready var camera_pivot: Node3D = %CameraPivot
@onready var spring_arm: SpringArm3D = %SpringArm3D
@onready var camera: Camera3D = %Camera3D
@onready var animation_player: AnimationPlayer = %AnimationPlayer

var gravity: float
var health: float
var _last_attack_time := -1.0
var _current_state := "Idle"


func _ready() -> void:
	gravity = ProjectSettings.get_setting("physics/3d/default_gravity") as float
	_apply_config()
	health = max_health
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if not Engine.is_editor_hint():
		GameManager.set_player(self)
		GameManager.update_player_health(health, max_health)
	_update_animation("Idle")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_rotate_camera(event.relative)
	if event.is_action_pressed("pause"):
		GameManager.toggle_pause()


func _physics_process(delta: float) -> void:
	_process_movement(delta)
	if Input.is_action_just_pressed("attack"):
		attack()


func _process_movement(delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction: Vector3 = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	var target_speed := sprint_speed if Input.is_action_pressed("sprint") and direction.length() > 0.01 else move_speed
	var target_velocity := direction * target_speed
	velocity.x = lerp(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = lerp(velocity.z, target_velocity.z, acceleration * delta)

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	move_and_slide()

	if direction.length() > 0.1:
		_look_toward_movement(direction)
		_update_animation("Run" if Input.is_action_pressed("sprint") else "Walk")
	else:
		_update_animation("Idle")


func attack() -> void:
	var time_now := Time.get_ticks_msec() / 1000.0
	if time_now - _last_attack_time < attack_cooldown:
		return
	_last_attack_time = time_now
	_update_animation("Attack")


func apply_damage(amount: float) -> void:
	health = max(0.0, health - amount)
	GameManager.update_player_health(health, max_health)
	if health <= 0.0:
		GameManager.handle_player_death()


func heal(amount: float) -> void:
	health = min(max_health, health + amount)
	GameManager.update_player_health(health, max_health)


func reset_state_after_respawn() -> void:
	velocity = Vector3.ZERO
	health = max_health
	GameManager.update_player_health(health, max_health)


func get_health_state() -> Dictionary:
	return {
		"current": health,
		"max": max_health
	}


func _rotate_camera(relative: Vector2) -> void:
	rotate_y(-relative.x * mouse_sensitivity)
	camera_pivot.rotate_x(-relative.y * mouse_sensitivity)
	camera_pivot.rotation_degrees.x = clamp(camera_pivot.rotation_degrees.x, -60.0, 45.0)


func _look_toward_movement(direction: Vector3) -> void:
	var flat_dir := Vector3(direction.x, 0, direction.z)
	if flat_dir.length() > 0.01:
		look_at(global_transform.origin + flat_dir, Vector3.UP)


func _update_animation(name: String) -> void:
	if _current_state == name:
		return
	_current_state = name
	if animation_player:
		animation_player.play(name)


func _apply_config() -> void:
	if not FileAccess.file_exists(config_path):
		return
	var json_text := FileAccess.get_file_as_string(config_path)
	var data = JSON.parse_string(json_text)
	if typeof(data) != TYPE_DICTIONARY:
		return
	move_speed = data.get("speed", move_speed)
	var sprint_mult := data.get("sprint_multiplier", sprint_speed / move_speed if move_speed != 0 else 1.0)
	sprint_speed = move_speed * sprint_mult
	jump_velocity = data.get("jump_force", jump_velocity)
	max_health = data.get("max_health", max_health)
	attack_damage = data.get("attack_damage", attack_damage)
	attack_cooldown = data.get("attack_cooldown", attack_cooldown)
