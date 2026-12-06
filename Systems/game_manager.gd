extends Node


const MAIN_MENU: String = "res://Stages/Main Menu/main_menu.tscn"
const GAME: String = "res://Stages/Game/game.tscn"

var uiManager: UIManager
var mapContainer: Node2D
var mapInspectCam: Camera2D
var mapNode: Node
var tileMapLayer: TileMapLayer
var ballCam: Camera2D
var ball: Ball
var flag: Flag

var currentHole: int = 0
var currentHolePar: int = 0
var strokes: int = 0

var scorecard: Dictionary[Map, Dictionary] = {}
var scoreNameColor: Dictionary[String, Color] = {
	"Hole-in-One!": Color(1.0, 1.0, 0.4),
	"Condor": Color(0.5, 0.5, 0.5),
	"Albatross": Color(0.5, 0.5, 0.5),
	"Eagle": Color(0.5, 0.5, 0.5),
	"Birdie": Color(0.5, 0.5, 0.5),
	"Parfect": Color(1.0, 0.0, 1.0),
	"Bogey": Color(0.5, 0.5, 0.5),
	"Double Bogey": Color(0.5, 0.5, 0.5),
	"Triple Bogey": Color(0.5, 0.5, 0.5)
}

enum Map { TestTwo = -2, TestOne = -1, Zero, One, Two, Three, Four, Five, Six, Seven, Eight, Nine, Ten }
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
	}),
	Map.Two: MapData.new({
		MapPath = "res://Stages/Maps/map_2.tscn",
		HoleNumber = 2,
		ParNumber = 2
	}),
	Map.Three: MapData.new({
		MapPath = "res://Stages/Maps/map_3.tscn",
		HoleNumber = 3,
		ParNumber = 2
	}),
	Map.Four: MapData.new({
		MapPath = "res://Stages/Maps/map_4.tscn",
		HoleNumber = 4,
		ParNumber = 4
	}),
	Map.Five: MapData.new({
		MapPath = "res://Stages/Maps/map_5.tscn",
		HoleNumber = 5,
		ParNumber = 2
	}),
	Map.Six: MapData.new({
		MapPath = "res://Stages/Maps/map_6.tscn",
		HoleNumber = 6,
		ParNumber = 0
	}),
	Map.Seven: MapData.new({
		MapPath = "res://Stages/Maps/map_7.tscn",
		HoleNumber = 7,
		ParNumber = 3
	}),
	Map.Eight: MapData.new({
		MapPath = "res://Stages/Maps/map_8.tscn",
		HoleNumber = 8,
		ParNumber = 0
	}),
	Map.Nine: MapData.new({
		MapPath = "res://Stages/Maps/map_9.tscn",
		HoleNumber = 9,
		ParNumber = 0
	}),
	Map.Ten: MapData.new({
		MapPath = "res://Stages/Maps/map_10.tscn",
		HoleNumber = 10,
		ParNumber = 0
	}),
}
var currentMap: Map = Map.Zero
var centerOfCurrentMap: Vector2

enum Skins { Default, Football, Basketball, Red, Heart, Godot, Snowflake, Bowlingball, Camouflage }
var SkinInfo: Dictionary[Skins, SkinData] = {
	Skins.Default: SkinData.new({
		Locked = false
	}),
	Skins.Football: SkinData.new({
		Locked = false
	}),
	Skins.Basketball: SkinData.new({
		Locked = false
	}),
	Skins.Red: SkinData.new({
		Locked = false
	}),
	Skins.Heart: SkinData.new({
		Locked = false
	}),
	Skins.Godot: SkinData.new({
		Locked = false
	}),
	Skins.Snowflake: SkinData.new({
		Locked = false
	}),
	Skins.Bowlingball: SkinData.new({
		Locked = false
	}),
	Skins.Camouflage: SkinData.new({
		Locked = false
	})
}
var currentBallSkin: Skins = Skins.Default

@warning_ignore("unused_signal")
signal selection_changed

func _ready() -> void:
	pass

func addStrokes(value: int = 1) -> void:
	strokes += value
	scorecard[currentMap]["strokes"] = strokes
	uiManager.updateLabels()

func getTotalStrokes() -> int:
	var total: int = 0
	for holeData in scorecard.values():
		total += holeData["strokes"]
	return total

func getTotalPar() -> int:
	var total: int = 0
	for holeData in scorecard.values():
		total += holeData["par"]
	return total

func getScoreName() -> String:
	if strokes == 1:
		SoundManager.playHoleInOneSound()
		return "Hole-in-One!"
	var diff: int = strokes - MapInfo[currentMap].ParNumber
	
	match diff:
		-4:
			SoundManager.playCondorSound()
			return "Condor"
		-3:
			SoundManager.playalbatrossSound()
			return "Albatross"
		-2:
			SoundManager.playeagleSound()
			return "Eagle"
		-1:
			SoundManager.playbirdieSound()
			return "Birdie"
		0:
			SoundManager.playParfectSound()
			return "Parfect"
		1:
			SoundManager.playbogeySound()
			return "Bogey"
		2:
			SoundManager.playdoubleBogeySound()
			return "Double Bogey"
		3:
			SoundManager.playTripleBogeySound()
			return "Triple Bogey"
		_:
			SoundManager.playOtherStrokesSound()
			if diff > 3:
				return str(diff) + " over Par"
			return str(diff) + " Strokes"

func holeCompleted() -> void:
	
	
	uiManager.updateScorecard()
	
	await get_tree().create_timer(6.0).timeout
	var nextMap: Map = (currentMap + 1) as Map
	if MapInfo.has(nextMap):
		changeMap(nextMap)
	else:
		print("You completed all maps!")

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
	scorecard[currentMap] = {
		"strokes": 0,
		"par": currentHolePar
	}
	
	if mapInspectCam:
		mapInspectCam.calculateCenterOfCurrentMap()
	
	uiManager.updateLabels()
	uiManager.scoreNameLabel.visible = false
	uiManager.scoreCardPanel.visible = false
	uiManager.inspectModePanel.visible = false


func changeCam(_nextCam: Camera2D = null) -> void:
	if ballCam.is_current():
		ball.isAiming = false
		ball.shootingPowerLine.visible = false
		ball.arrow.visible = false
		ball.animationPlayer.current_animation = ""
		
		uiManager.inspectModePanel.visible = true
		
		mapInspectCam.position = centerOfCurrentMap
		mapInspectCam.make_current()
		
		flag.playDropPinAnimation()
	else:
		if ball.sleeping:
			ball.arrow.visible = true
			ball.animationPlayer.current_animation = ball.arrowBounceAnimation
		
		uiManager.inspectModePanel.visible = false
		
		ballCam.make_current()
		
		flag.stopDropPinAnimation(3)
