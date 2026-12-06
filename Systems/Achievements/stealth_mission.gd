extends Node2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var area: Area2D = $Area2D

var inBush: bool = false
var timeout: bool = false
var timer: float = 0


func _ready() -> void:
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
	if not GameManager.AchievementInfo[GameManager.Achievements.StealthMission].Achieved:
		if inBush and not timeout:
			timer += delta
			if timer >= 5:
				timeout = true
				GameManager.completeAchievement(GameManager.Achievements.StealthMission)


func _on_body_entered(body: Node2D) -> void:
	if body == GameManager.ball:
		inBush = true
		var tween: Tween = create_tween()
		tween.tween_property(sprite, "modulate:a", 0.8, 0.5)

func _on_body_exited(body: Node2D) -> void:
	if body == GameManager.ball:
		inBush = false
		timer = 0
		var tween: Tween = create_tween()
		tween.tween_property(sprite, "modulate:a", 1.0, 0.5)
