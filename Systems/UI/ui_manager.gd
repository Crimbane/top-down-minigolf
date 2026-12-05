class_name UIManager
extends Control


@onready var strokesPanel: PanelContainer = %StrokesPanel
@onready var rigthPanel: VBoxContainer = %RightPanel
@onready var leftPanel: VBoxContainer = %LeftPanel
@onready var inspectModePanel: Control = %MapInspectModePanel
@onready var skinSelectionMenu: Control = %SkinSelectionMenu
@onready var escapeMenu: Control = %EscapeMenu
@onready var strokesLabel: Label = %StrokesValue
@onready var holeLabel: Label = %HoleValue
@onready var parLabel: Label = %ParValue
@onready var scoreNameLabel: Label = %ScoreNameLabel
@onready var scorecardUI: PanelContainer = %Scorecard
@onready var scoreGrid: GridContainer = %ScorecardGrid



func _ready() -> void:
	GameManager.uiManager = self

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Escape"):
		if not escapeMenu.visible and not skinSelectionMenu.visible:
			escapeMenu.visible = true
		elif escapeMenu.visible:
			escapeMenu.visible = false
		elif skinSelectionMenu.visible:
			skinSelectionMenu.visible = false

func updateLabels() -> void:
	strokesLabel.text = str(GameManager.strokes)
	holeLabel.text = str(GameManager.currentHole)
	parLabel.text = str(GameManager.currentHolePar)

func updateScorecard() -> void:
	await get_tree().create_timer(0.5).timeout
	scoreNameLabel.visible = true
	scoreNameLabel.text = GameManager.getScoreName()
	await get_tree().create_timer(1.5).timeout
	scorecardUI.visible = true
	for child in scoreGrid.get_children():
		child.queue_free()
	
	addScorecardLabel("Hole")
	addScorecardLabel("Par")
	addScorecardLabel("Strokes")
	
	for mapKey in GameManager.scorecard:
		var holeNumber: int = GameManager.MapInfo[mapKey].HoleNumber
		var parNumber: int = GameManager.MapInfo[mapKey].ParNumber
		var strokeNumber: int = GameManager.scorecard[mapKey]["strokes"]
		
		addScorecardLabel(str(holeNumber))
		addScorecardLabel(str(parNumber))
		addScorecardLabel(str(strokeNumber))
	
	addScorecardLabel("Total")
	addScorecardLabel(str(GameManager.getTotalPar()))
	addScorecardLabel(str(GameManager.getTotalStrokes()))


func addScorecardLabel(textValue: String) -> void:
	var label: Label = Label.new()
	label.text = textValue
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scoreGrid.add_child(label)
