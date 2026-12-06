extends Button


@export var skin: GameManager.Skins = GameManager.Skins.Default

@onready var skinSelectionMenu: Control = %SkinSelectionMenu
@onready var selected: Panel = $Selected
@onready var lock: Panel = $Locked


var isSkinUsed: bool = false
var locked: bool = false

func _ready() -> void:
	if GameManager.currentBallSkin == skin:
		isSkinUsed = true
		selected.visible = true
	
	if GameManager.SkinInfo[skin].Locked:
		locked = true
		lock.visible = true
	
	GameManager.selection_changed.connect(_on_selection_changed)
	GameManager.achievement_achieved.connect(_on_achievement_achieved)
	pressed.connect(_on_button_pressed)
	mouse_entered.connect(SoundManager.playSkinButtonHoverSound)

func _on_selection_changed() -> void:
	if GameManager.currentBallSkin == skin:
		isSkinUsed = true
		selected.visible = true
	else:
		isSkinUsed = false
		selected.visible = false

func _on_achievement_achieved() -> void:
	if not GameManager.SkinInfo[skin].Locked:
		locked = false
		lock.visible = false

func _on_button_pressed() -> void:
	SoundManager.playSkinButtonClickSound()
	
	if not locked and not isSkinUsed:
		SoundManager.skinEquipSound.play()
		var newSkin: String = GameManager.Skins.find_key(skin)
		GameManager.ball.skin = newSkin.to_lower()
		GameManager.currentBallSkin = skin
		
		skinSelectionMenu.visible = false
		GameManager.selection_changed.emit()
