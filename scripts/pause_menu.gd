extends CanvasLayer

@onready var resume_button: Button = %ResumeButton
@onready var quit_button: Button = %QuitButton


func _ready() -> void:
	visible = false
	resume_button.pressed.connect(_on_resume_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	if not Engine.is_editor_hint():
		GameManager.register_pause_menu(self)


func _on_resume_pressed() -> void:
	GameManager.toggle_pause()


func _on_quit_pressed() -> void:
	GameManager.quit_to_menu()
