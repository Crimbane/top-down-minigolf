extends Button


@export var achievement: GameManager.Achievements

@onready var tooltipContainer: VBoxContainer = %TooltipContainer
@onready var titleLabel: Label = %TitleLabel
@onready var descriptionLabel: Label = %DescriptionLabel
@onready var unlocksLabel: Label = %UnlocksLabel

var grayScaleShader: ShaderMaterial = material

func _ready() -> void:
	if GameManager.AchievementInfo[achievement].Achieved:
		grayScaleShader.set_shader_parameter("enabled", false)
	
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	GameManager.achievement_achieved.connect(_on_achievement_achieved)


func _on_mouse_entered() -> void:
	SoundManager.playAchievementHoverSound()
	
	var skinUnlock = GameManager.AchievementInfo[achievement].SkinUnlock
	
	tooltipContainer.global_position = global_position + get_rect().size / 2
	
	titleLabel.text = GameManager.AchievementInfo[achievement].Title
	descriptionLabel.text = GameManager.AchievementInfo[achievement].Description
	
	if achievement != GameManager.Achievements.Parfect:
		unlocksLabel.text = "Unlocks: " + GameManager.Skins.find_key(skinUnlock) + " Skin"
	else:
		unlocksLabel.text = "Unlocks: Nothing"
	
	tooltipContainer.visible = true

func _on_mouse_exited() -> void:
	tooltipContainer.visible = false


func _on_achievement_achieved() -> void:
	if GameManager.AchievementInfo[achievement].Achieved:
		grayScaleShader.set_shader_parameter("enabled", false)
