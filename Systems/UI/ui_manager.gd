class_name UIManager
extends Control


@onready var strokesPanel: PanelContainer = %StrokesPanel
@onready var rigthPanel: VBoxContainer = %RightPanel
@onready var leftPanel: VBoxContainer = %LeftPanel
@onready var inspectModePanel: Control = %MapInspectModePanel
@onready var skinSelectionMenu: Control = %SkinSelectionMenu
@onready var achievementsMenu: Control = %AchievementsMenu
@onready var escapeMenu: Control = %EscapeMenu
@onready var strokesLabel: Label = %StrokesValue
@onready var holeLabel: Label = %HoleValue
@onready var parLabel: Label = %ParValue
@onready var scoreNameLabel: Label = %ScoreNameLabel
@onready var scoreCardPanel: PanelContainer = %ScoreCardPanel
@onready var scoreGrid: GridContainer = %ScoreCardGrid
@onready var anyKeyLabel: Label = %AnyKeyLabel

var flashTween: Tween

var scoreCardLabelSettings: LabelSettings = LabelSettings.new()



func _ready() -> void:
	GameManager.uiManager = self
	
	scoreCardLabelSettings.font_size = 46
	scoreCardLabelSettings.outline_size = 6
	scoreCardLabelSettings.shadow_size = 8
	scoreCardLabelSettings.shadow_offset = Vector2(3, 3)
	scoreCardLabelSettings.shadow_color = Color(0, 0, 0, 60. / 255)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Escape"):
		if not escapeMenu.visible and not skinSelectionMenu.visible and not achievementsMenu.visible:
			escapeMenu.visible = true
		elif escapeMenu.visible:
			escapeMenu.visible = false
		elif skinSelectionMenu.visible:
			skinSelectionMenu.visible = false
		elif achievementsMenu.visible:
			achievementsMenu.visible = false

func updateLabels() -> void:
	strokesLabel.text = str(GameManager.strokes)
	holeLabel.text = str(GameManager.currentHole)
	parLabel.text = str(GameManager.currentHolePar)

func displayAchievementText(achievement: GameManager.Achievements) -> void:
	scoreNameLabel.visible = true
	scoreNameLabel.text = "Achievement Get!\n" + GameManager.AchievementInfo[achievement].Title
	scoreNameLabel.label_settings.font_color = Color(0.0, 0.0, 0.4)
	scoreNameLabel.label_settings.outline_color = Color(0.0, 0.0, 0.0)
	
	var tween: Tween = create_tween()
	scoreNameLabel.scale = Vector2(2, 2)
	tween.tween_property(scoreNameLabel, "scale", Vector2.ONE, 0.5)
	
	await get_tree().create_timer(2.0).timeout
	scoreNameLabel.visible = false


func updateScorecard() -> void:
	#await get_tree().create_timer(0.5).timeout
	
	scoreNameLabel.visible = true
	scoreNameLabel.text = GameManager.getScoreName()
	if GameManager.scoreNameColor.has(scoreNameLabel.text):
		scoreNameLabel.label_settings.font_color = GameManager.scoreNameColor[scoreNameLabel.text]
		scoreNameLabel.label_settings.outline_color = GameManager.scoreNameColor[scoreNameLabel.text] * 0.6
	else:
		scoreNameLabel.label_settings.font_color = Color.WHITE
		scoreNameLabel.label_settings.outline_color = Color.WHITE * 0.6
	
	var tween: Tween = create_tween()
	scoreNameLabel.scale = Vector2(2, 2)
	tween.tween_property(scoreNameLabel, "scale", Vector2.ONE, 0.5)
	
	await get_tree().create_timer(1.5).timeout
	scoreNameLabel.visible = false
	scoreCardPanel.visible = true
	for child in scoreGrid.get_children():
		child.queue_free()
	
	addScorecardLabel("HOLE")
	addScorecardLabel("PAR")
	addScorecardLabel("STROKES")
	
	for mapKey in GameManager.scorecard:
		var holeNumber: int = GameManager.MapInfo[mapKey].HoleNumber
		var parNumber: int = GameManager.MapInfo[mapKey].ParNumber
		var strokeNumber: int = GameManager.scorecard[mapKey]["strokes"]
		
		addScorecardLabel(str(holeNumber))
		addScorecardLabel(str(parNumber))
		addScorecardLabel(str(strokeNumber))
	
	addScorecardLabel("")
	addScorecardLabel("")
	addScorecardLabel("")
	
	addScorecardLabel("TOTAL")
	addScorecardLabel(str(GameManager.getTotalPar()))
	addScorecardLabel(str(GameManager.getTotalStrokes()))


func addScorecardLabel(textValue: String) -> void:
	var label: Label = Label.new()
	label.label_settings = scoreCardLabelSettings
	label.text = textValue
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scoreGrid.add_child(label)

func flashContinueLabel(textValue: String) -> void:
	if flashTween:
		flashTween.kill()
	if textValue == "stop":
		anyKeyLabel.modulate.a  = 0.0
	else:
		flashTween = create_tween().set_loops()
		flashTween.tween_property(anyKeyLabel, "modulate:a", 1.0, 1.2).set_trans(Tween.TRANS_SINE)
		flashTween.tween_property(anyKeyLabel, "modulate:a", 0.4, 1.2).set_trans(Tween.TRANS_SINE)
