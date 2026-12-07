class_name Flag
extends Area2D


@onready var animationPlayer: AnimationPlayer = $AnimationPlayer
@onready var pinDrop: Sprite2D = $PinDrop


var gravityForce: float = 1000
var ballOnGoal: bool = false
var timeOut: bool = false
var timeOnGoal: float = 0

var dropPinAnimation: String = "Drop Pin Bounce"

func _ready() -> void:
	GameManager.flag = self
	
	playDropPinAnimation()
	stopDropPinAnimation(3.0)
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _physics_process(delta: float) -> void:
	if ballOnGoal and not timeOut:
		var dist = GameManager.ball.global_position.distance_to(global_position)
		var dir = GameManager.ball.global_position.direction_to(global_position)
		
		if dist > 5 and dist < 24.5:
			GameManager.ball.apply_central_force(dir * gravityForce)
			GameManager.ball._on_collision(self)
		if dist < 15:
			GameManager.ball.linear_damp = 6
			timeOnGoal += delta
			if timeOnGoal >= 0.3:
				timeOut = true
				
				GameManager.ball.collision.set_deferred("disabled", true)
				GameManager.ball.completedHole = true
				GameManager.ball.linear_damp = 100
				
				playHoleSounds()
				
				var tween: Tween = create_tween()
				tween.tween_property(GameManager.ball.texture, "scale", Vector2(0.075, 0.075), 0.5)
				tween.parallel().tween_property(GameManager.ball.texture, "self_modulate", Color(0.5, 0.5, 0.5), 0.5)
				await tween.finished
				
				#print("Score!")
				# Code for when ball enters hole
				GameManager.holeCompleted()



func _on_body_entered(body: Node2D) -> void:
	if body == GameManager.ball:
		ballOnGoal = true

func _on_body_exited(body: Node2D) -> void:
	if body == GameManager.ball:
		ballOnGoal = false
		timeOnGoal = 0
		GameManager.ball.linear_damp = 0


func playDropPinAnimation() -> void:
	pinDrop.visible = true
	animationPlayer.current_animation = dropPinAnimation

func stopDropPinAnimation(delay: float = 0.0) -> void:
	await get_tree().create_timer(delay).timeout
	if not GameManager.mapInspectCam.is_current():
		pinDrop.visible = false
		animationPlayer.current_animation = ""

func playHoleSounds() -> void:
	await get_tree().create_timer(0.4).timeout
	SoundManager.playHoleDropSound()
