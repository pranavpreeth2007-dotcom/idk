extends Area3D

@export_enum("health", "objective") var pickup_type := "health"
@export var amount := 25.0
@export var objective_text := "Objective item collected."


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if body != GameManager.player:
		return
	if pickup_type == "health":
		if GameManager.player and GameManager.player.has_method("heal"):
			GameManager.player.heal(amount)
	elif pickup_type == "objective":
		GameManager.notify_objective(objective_text)
	queue_free()
