extends Node2D


@onready var strokesOverlap: Area2D = %StrokesOverlapArea
@onready var rightpanelOverlap: Area2D = %RightpanelOverlapArea
@onready var leftpanelOverlap: Area2D = %LeftpanelOverlapArea

var viewportSize: Vector2

func _ready() -> void:
	GameManager.mapContainer = self
	GameManager.changeMap(GameManager.Map.Three)
	
	viewportSize = get_viewport_rect().size
	
	
	var strokesPanel = GameManager.uiManager.strokesPanel
	var rightPanel = GameManager.uiManager.rigthPanel
	var leftPanel = GameManager.uiManager.leftPanel
	strokesOverlap.area_entered.connect(_on_area_entered.bind(strokesPanel))
	strokesOverlap.area_exited.connect(_on_area_exited.bind(strokesPanel))
	rightpanelOverlap.area_entered.connect(_on_area_entered.bind(rightPanel))
	rightpanelOverlap.area_exited.connect(_on_area_exited.bind(rightPanel))
	leftpanelOverlap.area_entered.connect(_on_area_entered.bind(leftPanel))
	leftpanelOverlap.area_exited.connect(_on_area_exited.bind(leftPanel))


func _physics_process(_delta: float) -> void:
	if ready:
		var camPos: Vector2
		if GameManager.ballCam.is_current():
			camPos = GameManager.ballCam.get_screen_center_position()
		else:
			camPos = GameManager.mapInspectCam.get_screen_center_position()
		
		strokesOverlap.global_position = camPos - Vector2(0, viewportSize.y / 2 - 110)
		rightpanelOverlap.global_position = camPos - Vector2(viewportSize.x / 2 - 1810, viewportSize.y / 2 - 307)
		leftpanelOverlap.global_position = camPos - Vector2(viewportSize.x / 2 - 109.5, viewportSize.y / 2 - 249)


func _on_area_entered(area: Area2D, panel: Control) -> void:
	if area.is_in_group("Flag"):
		var tween: Tween = create_tween()
		tween.tween_property(panel, "modulate:a", 0.5, 0.5)

func _on_area_exited(area: Area2D, panel: Control) -> void:
	if area.is_in_group("Flag"):
		var tween: Tween = create_tween()
		tween.tween_property(panel, "modulate:a", 1.0, 0.5)
