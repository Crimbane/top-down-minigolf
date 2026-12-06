extends Area2D



func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not GameManager.AchievementInfo[GameManager.Achievements.SlamDunkTime].Achieved:
		if body == GameManager.ball:
			GameManager.completeAchievement(GameManager.Achievements.SlamDunkTime)
