class_name UIManager
extends Control


@onready var infoText: RichTextLabel = %InfoText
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
	
	var holeLabelSize = Vector2(250, 75)
	var parLabelSize = Vector2(150, 75)
	var strokesLabelSize = Vector2(300, 75)
	var holeLabelSize2 = Vector2(250, 100)
	var parLabelSize2 = Vector2(150, 100)
	var strokesLabelSize2 = Vector2(300, 100)
	var labelBorderWidth = Vector4i(6, 0, 6, 0)
	var labelBorderWidth2 = Vector4i(6, 6, 6, 0)
	var labelBorderWidth3 = Vector4i(0, 6, 0, 0)
	var expandMargin = Vector4i(12, 0, 12, 0)
	
	
	addScorecardLabel("HOLE", holeLabelSize)
	addScorecardLabel("PAR", parLabelSize, labelBorderWidth, expandMargin)
	addScorecardLabel("STROKES", strokesLabelSize)
	
	for mapKey in GameManager.scorecard:
		var holeNumber: int = GameManager.MapInfo[mapKey].HoleNumber
		var parNumber: int = GameManager.MapInfo[mapKey].ParNumber
		var strokeNumber: int = GameManager.scorecard[mapKey]["strokes"]
		
		addScorecardLabel(str(holeNumber), holeLabelSize)
		addScorecardLabel(str(parNumber), parLabelSize, labelBorderWidth, expandMargin)
		addScorecardLabel(str(strokeNumber), strokesLabelSize)
	
	addScorecardLabel("TOTAL", holeLabelSize2, labelBorderWidth3)
	addScorecardLabel(str(GameManager.getTotalPar()), parLabelSize2, labelBorderWidth2, expandMargin)
	addScorecardLabel(str(GameManager.getTotalStrokes()), strokesLabelSize2, labelBorderWidth3)


func addScorecardLabel(
						textValue: String,
						labelSize: Vector2 = Vector2.ZERO,
						border: Vector4i = Vector4i.ZERO,
						margin: Vector4i = Vector4i.ZERO
					) -> void:
	
	var label: Label = Label.new()
	var styleBox: StyleBoxFlat = StyleBoxFlat.new()
	
	styleBox.bg_color.a = 0
	styleBox.border_color = Color(0.5, 0.35, 0.2)
	
	styleBox.border_width_left = border.x
	styleBox.border_width_top = border.y
	styleBox.border_width_right = border.z
	styleBox.border_width_bottom = border.w
	
	styleBox.expand_margin_left = margin.x
	styleBox.expand_margin_top = margin.y
	styleBox.expand_margin_right = margin.z
	styleBox.expand_margin_bottom = margin.w
	
	
	label.add_theme_stylebox_override("normal", styleBox)
	label.custom_minimum_size = labelSize
	label.label_settings = scoreCardLabelSettings
	label.text = textValue
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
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
