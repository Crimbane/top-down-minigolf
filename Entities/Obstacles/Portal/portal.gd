class_name Portal
extends Area2D


@export var targetPortal: Portal
@export var gravityForce: float = 100

var applyBoost: bool = false
var isPrimary: bool = false
var ballOnPortal: bool = false
var blockTeleport: bool = false

func _ready() -> void:
	if targetPortal and not targetPortal.isPrimary:
		isPrimary = true
		var randColor = Color.from_hsv(randf_range(0.5, 1.0), 0.8, 0.8)
		modulate = randColor
		targetPortal.modulate = randColor
	
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _physics_process(_delta: float) -> void:
	if ballOnPortal:
		var dist = GameManager.ball.global_position.distance_to(global_position)
		var dir = GameManager.ball.global_position.direction_to(global_position)
		
		if not GameManager.ball.wasTeleported:
			if dist > 5 and dist < 24.5:
				GameManager.ball.apply_central_force(dir * gravityForce)
				GameManager.ball._on_collision(self)
			if dist < 15:
				GameManager.ball.linear_damp = 4
				handleTeleporting()

func _on_body_entered(body: Node2D) -> void:
	if body == GameManager.ball:
		ballOnPortal = true

func _on_body_exited(body: Node2D) -> void:
	if body == GameManager.ball:
		ballOnPortal = false
		GameManager.ball.linear_damp = 0
		if GameManager.ball.wasTeleported:
			if not blockTeleport:
				GameManager.ball.wasTeleported = false
			else:
				blockTeleport = false

func handleTeleporting() -> void:
	GameManager.ball.wasTeleported = true
	blockTeleport = true
	await get_tree().create_timer(0.001).timeout
	SoundManager.portalSound.play()
	GameManager.ball.global_position = targetPortal.global_position
