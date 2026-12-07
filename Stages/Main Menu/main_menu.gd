extends Node

@export var startButton: Button
@export var settingsButton: Button
@export var quitButton: Button

@onready var settingsMenu: Control = %EscapeMenu

func _ready() -> void:
	startButton.pressed.connect(startGame)
	settingsButton.pressed.connect(openSettings)
	quitButton.pressed.connect(quitGame)
	
	startButton.mouse_entered.connect(SoundManager.playButtonHoverSound)
	settingsButton.mouse_entered.connect(SoundManager.playButtonHoverSound)
	quitButton.mouse_entered.connect(SoundManager.playButtonHoverSound)
	

func startGame() -> void:
	SoundManager.playRandomTrack()
	SoundManager.playButtonClickSound()
	
	GameManager.resetReferences()
	
	get_tree().change_scene_to_file(GameManager.GAME)

func openSettings() -> void:
	SoundManager.playButtonClickSound()
	settingsMenu.visible = true

func quitGame() -> void:
	get_tree().quit()
