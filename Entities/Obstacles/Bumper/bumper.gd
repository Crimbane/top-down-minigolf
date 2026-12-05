extends StaticBody2D


@export var bouncePower: float = 1000

@onready var animationPlayer: AnimationPlayer = $AnimationPlayer


func playBounceAnimation() -> void:
	animationPlayer.current_animation = "bumper_bounce"
	SoundManager.playBumperSound()
