extends Button


func _ready() -> void:
	pressed.connect(GameManager.changeCam)
	
	pressed.connect(SoundManager.playButtonClickSound)
	mouse_entered.connect(SoundManager.playButtonHoverSound)
