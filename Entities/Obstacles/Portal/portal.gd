class_name Portal
extends Area2D


@export var targetPortal: Portal

var isPrimary: bool = false

func _ready() -> void:
	if targetPortal and not targetPortal.isPrimary:
		isPrimary = true
		var randColor = Color.from_hsv(randf(), randf_range(0.4, 0.8), 0.8)
		modulate = randColor
		targetPortal.modulate = randColor
	
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body == GameManager.ball:
		if not GameManager.ball.wasTeleported:
			handleTeleporting()
		else:
			GameManager.ball.wasTeleported = false


func handleTeleporting() -> void:
	GameManager.ball.wasTeleported = true
	await get_tree().create_timer(0.001).timeout
	GameManager.ball.global_position = targetPortal.global_position
