extends Button



func _ready() -> void:
	pressed.connect(_on_button_pressed)
	mouse_entered.connect(SoundManager.playButtonHoverSound)


func _on_button_pressed() -> void:
	SoundManager.playButtonClickSound()
	get_tree().change_scene_to_file(GameManager.MAIN_MENU)
