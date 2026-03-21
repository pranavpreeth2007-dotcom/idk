extends CharacterBody3D

@export var patrol_speed := 3.0
@export var chase_speed := 5.0
@export var detection_radius := 12.0
@export var attack_distance := 1.8
@export var attack_damage := 12.0
@export var attack_cooldown := 1.2
@export var max_health := 60.0
@export var patrol_points: Array[NodePath] = []
@export var config_path := "res://config/enemy_config.json"

@onready var nav_agent: NavigationAgent3D = %NavigationAgent3D
@onready var animation_player: AnimationPlayer = %AnimationPlayer

enum State {IDLE, PATROL, CHASE, ATTACK, DEAD}

var _state: State = State.PATROL
var _current_patrol_index := 0
var _target_player: CharacterBody3D
var _last_attack_time := -10.0
var _health: float
var _lost_timer := 0.0
var _lost_timeout := 3.0


func _ready() -> void:
	_apply_config()
	_health = max_health
	nav_agent.target_desired_distance = attack_distance * 0.9
	nav_agent.path_max_distance = 64.0
	nav_agent.avoidance_enabled = true
	_update_animation("Idle")


func _physics_process(delta: float) -> void:
	if _state == State.DEAD:
		return

	if not _target_player and GameManager.player:
		_target_player = GameManager.player

	_update_state(delta)

	match _state:
		State.IDLE:
			_process_idle(delta)
		State.PATROL:
			_process_patrol(delta)
		State.CHASE:
			_process_chase(delta)
		State.ATTACK:
			_process_attack(delta)


func _apply_config() -> void:
	if not FileAccess.file_exists(config_path):
		return
	var json_text := FileAccess.get_file_as_string(config_path)
	var data = JSON.parse_string(json_text)
	if typeof(data) != TYPE_DICTIONARY:
		return
	patrol_speed = data.get("patrol_speed", patrol_speed)
	chase_speed = data.get("chase_speed", chase_speed)
	detection_radius = data.get("detection_range", detection_radius)
	attack_distance = data.get("attack_range", attack_distance)
	attack_damage = data.get("damage", attack_damage)
	attack_cooldown = data.get("attack_cooldown", attack_cooldown)
	max_health = data.get("health", max_health)


func _update_state(delta: float) -> void:
	if _health <= 0.0:
		_set_state(State.DEAD)
		_die()
		return

	if not _target_player:
		if patrol_points.is_empty():
			_set_state(State.IDLE)
		else:
			_set_state(State.PATROL)
		return

	var dist := global_transform.origin.distance_to(_target_player.global_transform.origin)
	if dist <= attack_distance * 0.95:
		_set_state(State.ATTACK)
		return
	if dist <= detection_radius:
		_lost_timer = 0.0
		_set_state(State.CHASE)
		return

	if _state == State.CHASE:
		_lost_timer += delta
		if _lost_timer > _lost_timeout:
			_target_player = null

	if patrol_points.is_empty():
		_set_state(State.IDLE)
	else:
		_set_state(State.PATROL)


func _process_idle(_delta: float) -> void:
	velocity = Vector3.ZERO
	move_and_slide()
	_update_animation("Idle")


func _process_patrol(delta: float) -> void:
	if patrol_points.is_empty():
		_process_idle(delta)
		return

	var target_point: Node3D = get_node_or_null(patrol_points[_current_patrol_index]) as Node3D
	if not target_point:
		_process_idle(delta)
		return

	_move_toward(target_point.global_transform.origin, patrol_speed)

	if global_transform.origin.distance_to(target_point.global_transform.origin) <= 0.6:
		_current_patrol_index = (_current_patrol_index + 1) % patrol_points.size()
	_update_animation("Walk")


func _process_chase(_delta: float) -> void:
	if not _target_player:
		_set_state(State.PATROL)
		return
	var player_pos := _target_player.global_transform.origin
	_move_toward(player_pos, chase_speed)
	_update_animation("Run")


func _process_attack(_delta: float) -> void:
	if not _target_player:
		_set_state(State.PATROL)
		return
	var dist := global_transform.origin.distance_to(_target_player.global_transform.origin)
	if dist > attack_distance * 1.1:
		_set_state(State.CHASE)
		return
	_face_target(_target_player.global_transform.origin)
	_attempt_attack()


func _move_toward(target_position: Vector3, speed: float) -> void:
	nav_agent.set_target_position(target_position)
	if nav_agent.is_navigation_finished():
		velocity = Vector3.ZERO
		move_and_slide()
		return
	var next_point := nav_agent.get_next_path_position()
	var desired_velocity := (next_point - global_transform.origin).normalized() * speed
	velocity.x = desired_velocity.x
	velocity.z = desired_velocity.z
	velocity.y = 0
	move_and_slide()
	_face_target(next_point)


func _face_target(target: Vector3) -> void:
	look_at(Vector3(target.x, global_transform.origin.y, target.z), Vector3.UP)


func _attempt_attack() -> void:
	var time_now := Time.get_ticks_msec() / 1000.0
	if time_now - _last_attack_time < attack_cooldown:
		return
	_last_attack_time = time_now
	_update_animation("Attack")
	GameManager.damage_player(attack_damage)


func apply_damage(amount: float) -> void:
	if _state == State.DEAD:
		return
	_health = max(0.0, _health - amount)
	if _health <= 0.0:
		_set_state(State.DEAD)
		_die()


func _die() -> void:
	velocity = Vector3.ZERO
	move_and_slide()
	_update_animation("Idle")
	nav_agent.set_navigation_map(null)
	$CollisionShape3D.disabled = true
	await get_tree().process_frame
	queue_free()


func _set_state(new_state: State) -> void:
	_state = new_state


func _update_animation(name: String) -> void:
	if animation_player:
		animation_player.play(name)
