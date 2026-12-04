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
