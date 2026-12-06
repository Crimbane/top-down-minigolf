extends Button


@onready var escapeMenu: Control = %EscapeMenu

func _ready() -> void:
	pressed.connect(_on_button_pressed)
	mouse_entered.connect(SoundManager.playButtonHoverSound)

func _on_button_pressed() -> void:
	escapeMenu.visible = false
	SoundManager.playExitButtonClickSound()
	GameManager.saveGame()
