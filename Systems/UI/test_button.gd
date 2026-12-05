extends Button


@export var map: GameManager.Map


func _ready() -> void:
	pressed.connect(_on_button_press)
	mouse_entered.connect(SoundManager.playButtonHoverSound)

func _on_button_press() -> void:
	GameManager.changeMap(map)
	SoundManager.playButtonClickSound()
