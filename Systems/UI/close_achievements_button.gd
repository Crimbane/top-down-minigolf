extends Button


@onready var achievementsMenu: Control = %AchievementsMenu

func _ready() -> void:
	pressed.connect(_on_button_pressed)
	mouse_entered.connect(SoundManager.playButtonHoverSound)

func _on_button_pressed() -> void:
	achievementsMenu.visible = false
	SoundManager.playExitButtonClickSound()
