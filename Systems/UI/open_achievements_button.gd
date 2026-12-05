extends Button


@onready var achievementsMenu: Control = %AchievementsMenu

func _ready() -> void:
	pressed.connect(_on_button_pressed)

func _on_button_pressed() -> void:
	achievementsMenu.visible = true
	if GameManager.ball.isAiming:
			GameManager.ball.isAiming = false
			GameManager.ball.shootingPowerLine.visible = false
