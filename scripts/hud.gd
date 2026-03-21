extends CanvasLayer

@onready var health_bar: ProgressBar = %HealthBar
@onready var health_label: Label = %HealthLabel
@onready var objective_label: Label = %ObjectiveLabel


func _ready() -> void:
	if not Engine.is_editor_hint():
		GameManager.register_hud(self)


func update_health(current: float, max_value: float) -> void:
	if not health_bar:
		return
	health_bar.max_value = max_value
	health_bar.value = current
	if health_label:
		health_label.text = "HP: %d / %d" % [int(current), int(max_value)]


func update_objective(text: String) -> void:
	if objective_label:
		objective_label.text = text
