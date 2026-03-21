extends Area3D

@export var checkpoint_message := "Checkpoint reached."


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if body != GameManager.player:
		return
	GameManager.set_checkpoint(global_transform.origin)
	GameManager.notify_objective(checkpoint_message)
