extends Control

@onready var play_button: Button = %PlayButton
@onready var settings_button: Button = %SettingsButton
@onready var quit_button: Button = %QuitButton
@onready var settings_panel: Control = %SettingsPanel
@onready var back_button: Button = %BackButton


func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	back_button.pressed.connect(_on_back_pressed)
	settings_panel.visible = false
	get_tree().paused = false
	GameManager.is_dead = false
	GameManager.is_paused = false


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/Main.tscn")


func _on_settings_pressed() -> void:
	settings_panel.visible = true


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_back_pressed() -> void:
	settings_panel.visible = false
