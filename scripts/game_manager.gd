extends Node

@export var default_checkpoint := Vector3.ZERO

var player: CharacterBody3D
var hud
var current_objective: String = "Reach the checkpoint."
var checkpoint_position: Vector3
var is_paused := false


func _ready() -> void:
	checkpoint_position = default_checkpoint
	if Engine.is_editor_hint():
		return
	get_tree().paused = false


func set_player(new_player: CharacterBody3D) -> void:
	player = new_player
	if player.has_method("get_health_state"):
		var health_state = player.get_health_state()
		_update_hud_health(health_state.current, health_state.max)


func register_hud(new_hud) -> void:
	hud = new_hud
	_update_hud_objective(current_objective)
	if player and player.has_method("get_health_state"):
		var health_state = player.get_health_state()
		_update_hud_health(health_state.current, health_state.max)


func set_checkpoint(position: Vector3) -> void:
	checkpoint_position = position
	_update_hud_objective("Checkpoint saved. Explore or fight the enemy.")


func update_player_health(current: float, max_value: float) -> void:
	_update_hud_health(current, max_value)


func notify_objective(text: String) -> void:
	current_objective = text
	_update_hud_objective(text)


func handle_player_death() -> void:
	if player:
		respawn_player()


func respawn_player() -> void:
	if not player:
		return
	player.global_transform.origin = checkpoint_position
	if player.has_method("reset_state_after_respawn"):
		player.reset_state_after_respawn()
	var health_state = player.get_health_state()
	_update_hud_health(health_state.current, health_state.max)
	_update_hud_objective("Respawned. Reach the checkpoint or defeat the enemy.")


func damage_player(amount: float) -> void:
	if player and player.has_method("apply_damage"):
		player.apply_damage(amount)


func toggle_pause() -> void:
	is_paused = not is_paused
	get_tree().paused = is_paused
	_update_hud_objective(is_paused ? "Paused" : current_objective)


func _update_hud_health(current: float, max_value: float) -> void:
	if hud and hud.has_method("update_health"):
		hud.update_health(current, max_value)


func _update_hud_objective(text: String) -> void:
	if hud and hud.has_method("update_objective"):
		hud.update_objective(text)
