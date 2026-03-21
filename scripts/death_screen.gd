extends CanvasLayer

@onready var respawn_button: Button = %RespawnButton
@onready var label: Label = %DeathLabel


func _ready() -> void:
	visible = false
	respawn_button.pressed.connect(_on_respawn_pressed)
	if not Engine.is_editor_hint():
		GameManager.register_death_screen(self)


func show_screen() -> void:
	visible = true


func _on_respawn_pressed() -> void:
	GameManager.respawn_player()

