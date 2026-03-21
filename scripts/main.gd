extends Node3D

@export var player_scene: PackedScene = preload("res://scenes/player/Player.tscn")
@export var enemy_scene: PackedScene = preload("res://scenes/enemy/Enemy.tscn")
@export var hud_scene: PackedScene = preload("res://scenes/ui/HUD.tscn")
@export var initial_objective := "Reach the checkpoint and defeat the enemy."

@onready var player_spawn: Marker3D = %PlayerSpawn
@onready var enemy_spawn: Marker3D = %EnemySpawn
@onready var checkpoint_area: Area3D = %CheckpointArea
@onready var entities: Node3D = %Entities
@onready var checkpoint_marker: Node3D = %CheckpointMarker


func _ready() -> void:
	_spawn_player()
	_spawn_enemy()
	_attach_hud()
	GameManager.set_checkpoint(checkpoint_marker.global_transform.origin)
	GameManager.notify_objective(initial_objective)
	checkpoint_area.body_entered.connect(_on_checkpoint_body_entered)


func _spawn_player() -> void:
	var player = player_scene.instantiate()
	player.global_transform.origin = player_spawn.global_transform.origin
	entities.add_child(player)
	GameManager.set_player(player)


func _spawn_enemy() -> void:
	var enemy = enemy_scene.instantiate()
	enemy.global_transform.origin = enemy_spawn.global_transform.origin
	entities.add_child(enemy)
	var patrol_points: Array[NodePath] = []
	if enemy_spawn.has_node("PatrolPointA"):
		patrol_points.append(enemy_spawn.get_node("PatrolPointA").get_path())
	if enemy_spawn.has_node("PatrolPointB"):
		patrol_points.append(enemy_spawn.get_node("PatrolPointB").get_path())
	if patrol_points.size() > 0:
		enemy.patrol_points = patrol_points


func _attach_hud() -> void:
	var hud = hud_scene.instantiate()
	add_child(hud)
	GameManager.register_hud(hud)


func _on_checkpoint_body_entered(body: Node) -> void:
	if body is CharacterBody3D and body == GameManager.player:
		GameManager.set_checkpoint(checkpoint_marker.global_transform.origin)
		GameManager.notify_objective("Checkpoint updated. Eliminate the enemy.")
