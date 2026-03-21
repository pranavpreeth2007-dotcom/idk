extends Node3D

@export var player_scene: PackedScene = preload("res://scenes/player/Player.tscn")
@export var enemy_scene: PackedScene = preload("res://scenes/enemy/Enemy.tscn")
@export var initial_objective := "Reach the checkpoint and defeat the enemies."

@onready var player_spawn: Marker3D = %PlayerSpawn
@onready var enemy_spawns: Node3D = %EnemySpawns
@onready var entities: Node3D = %Entities
@onready var pause_menu = %PauseMenu
@onready var death_screen = %DeathScreen


func _ready() -> void:
	GameManager.register_pause_menu(pause_menu)
	GameManager.register_death_screen(death_screen)
	_spawn_player()
	_spawn_enemies()
	GameManager.set_checkpoint(player_spawn.global_transform.origin)
	GameManager.notify_objective(initial_objective)


func _spawn_player() -> void:
	var player = player_scene.instantiate()
	player.global_transform.origin = player_spawn.global_transform.origin
	entities.add_child(player)
	GameManager.set_player(player)


func _spawn_enemies() -> void:
	for spawn in enemy_spawns.get_children():
		if not (spawn is Marker3D):
			continue
		var enemy = enemy_scene.instantiate()
		enemy.global_transform.origin = spawn.global_transform.origin
		var patrol_points: Array[NodePath] = []
		for child in spawn.get_children():
			if child is Marker3D:
				patrol_points.append(child.get_path())
		if patrol_points.size() > 0:
			enemy.patrol_points = patrol_points
		entities.add_child(enemy)
