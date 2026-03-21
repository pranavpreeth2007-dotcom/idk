extends CharacterBody3D

@export var patrol_speed := 3.0
@export var chase_speed := 5.0
@export var detection_radius := 12.0
@export var attack_distance := 1.8
@export var attack_damage := 12.0
@export var attack_cooldown := 1.2
@export var patrol_points: Array[NodePath] = []

@onready var nav_agent: NavigationAgent3D = %NavigationAgent3D
@onready var animation_player: AnimationPlayer = %AnimationPlayer

var _state := "patrol"
var _current_patrol_index := 0
var _target_player: CharacterBody3D
var _last_attack_time := -10.0


func _ready() -> void:
	nav_agent.target_desired_distance = attack_distance * 0.9
	nav_agent.path_max_distance = 64.0
	nav_agent.avoidance_enabled = true


func _physics_process(delta: float) -> void:
	if not _target_player and GameManager.player:
		_target_player = GameManager.player

	_update_state()

	match _state:
		"patrol":
			_process_patrol(delta)
		"chase":
			_process_chase(delta)


func _update_state() -> void:
	if _target_player:
		var dist := global_transform.origin.distance_to(_target_player.global_transform.origin)
		if dist <= detection_radius:
			_state = "chase"
			return
	_state = "patrol"


func _process_patrol(delta: float) -> void:
	if patrol_points.is_empty():
		velocity = Vector3.ZERO
		_update_animation("Idle")
		return

	var target_point: Node3D = get_node_or_null(patrol_points[_current_patrol_index]) as Node3D
	if not target_point:
		_update_animation("Idle")
		return

	_move_toward(target_point.global_transform.origin, patrol_speed, delta)

	if global_transform.origin.distance_to(target_point.global_transform.origin) <= 0.6:
		_current_patrol_index = (_current_patrol_index + 1) % patrol_points.size()
	_update_animation("Walk")


func _process_chase(delta: float) -> void:
	if not _target_player:
		return
	var player_pos := _target_player.global_transform.origin
	var distance := global_transform.origin.distance_to(player_pos)

	if distance <= attack_distance:
		_attempt_attack()
		velocity = Vector3.ZERO
		move_and_slide()
		return

	_move_toward(player_pos, chase_speed, delta)
	_update_animation("Run")


func _move_toward(target_position: Vector3, speed: float, delta: float) -> void:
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
	look_at(Vector3(next_point.x, global_transform.origin.y, next_point.z), Vector3.UP)


func _attempt_attack() -> void:
	var time_now := Time.get_ticks_msec() / 1000.0
	if time_now - _last_attack_time < attack_cooldown:
		return
	_last_attack_time = time_now
	_update_animation("Attack")
	GameManager.damage_player(attack_damage)


func _update_animation(name: String) -> void:
	if animation_player:
		animation_player.play(name)
