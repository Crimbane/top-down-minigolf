extends Node


var uiManager: UIManager
var mapContainer: Node2D
var mapInspectCam: Camera2D
var mapNode: Node
var tileMapLayer: TileMapLayer
var ballCam: Camera2D
var ball: Ball

var currentHole: int = 0
var currentHolePar: int = 0
var strokes: int = 0

enum Map { TestTwo = -2, TestOne = -1, Zero, One, Two }
var MapInfo: Dictionary[Map, MapData] = {
	Map.TestOne: MapData.new({
		MapPath = "res://Stages/Maps/test_map.tscn",
		HoleNumber = -1,
		ParNumber = 6
	}),
	Map.TestTwo: MapData.new({
		MapPath = "res://Stages/Maps/test_map2.tscn",
		HoleNumber = -2,
		ParNumber = 7
	}),
	Map.One: MapData.new({
		MapPath = "res://Stages/Maps/map_1.tscn",
		HoleNumber = 1,
		ParNumber = 2
	})
}
var currentMap: Map = Map.Zero
var centerOfCurrentMap: Vector2

func _ready() -> void:
	pass

func addStrokes(value: int = 1) -> void:
	strokes += value
	uiManager.updateLabels()


func changeMap(nextMap: Map) -> void:
	if nextMap == currentMap:
		return
	
	var nextMapScene: PackedScene = load(MapInfo[nextMap].MapPath)
	if nextMapScene == null:
		return
	
	if mapNode != null:
		mapNode.queue_free()
		mapNode = null
	
	mapNode = nextMapScene.instantiate()
	mapContainer.add_child(mapNode)
	
	currentMap = nextMap
	currentHole = MapInfo[nextMap].HoleNumber
	currentHolePar = MapInfo[nextMap].ParNumber
	strokes = 0
	
	uiManager.updateLabels()
	uiManager.InspectModePanel.visible = false


func changeCam(_nextCam: Camera2D = null) -> void:
	if ballCam.is_current():
		ball.isAiming = false
		ball.shootingPowerLine.visible = false
		ball.arrow.visible = false
		ball.animationPlayer.current_animation = ""
		
		uiManager.InspectModePanel.visible = true
		
		mapInspectCam.position = centerOfCurrentMap
		mapInspectCam.make_current()
	else:
		if ball.sleeping:
			ball.arrow.visible = true
			ball.animationPlayer.current_animation = ball.arrowBounceAnimation
		
		uiManager.InspectModePanel.visible = false
		
		ballCam.make_current()
