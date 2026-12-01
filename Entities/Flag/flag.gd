extends Area2D


var gravityForce: float = 1000
var ballOnGoal: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _physics_process(_delta: float) -> void:
	if ballOnGoal:
		var dist = GameManager.ball.global_position.distance_to(global_position)
		var dir = GameManager.ball.global_position.direction_to(global_position)
		
		if dist > 5 and dist < 24.5:
			GameManager.ball.apply_central_force(dir * gravityForce)
			GameManager.ball._on_collision(self)
		if dist < 15:
			GameManager.ball.linear_damp = 6
			# Code for when ball enters hole



func _on_body_entered(body: Node2D) -> void:
	if body == GameManager.ball:
		ballOnGoal = true

func _on_body_exited(body: Node2D) -> void:
	if body == GameManager.ball:
		ballOnGoal = false
		GameManager.ball.linear_damp = 0
