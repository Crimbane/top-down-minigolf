extends Node


const MAIN_MENU: String = "res://Stages/Main Menu/main_menu.tscn"
const GAME: String = "res://Stages/Game/game.tscn"
const CREDITS: String = "res://Stages/Credits/credits.tscn"
const SAVE_PATH = "user://savegame.json"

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

var parCounter: int = 0
var parInARowCounter: int = 0
var holeInOneCounter: int = 0

var waitingForContinue: bool = false

var scorecard: Dictionary[Map, Dictionary] = {}
var scoreNameColor: Dictionary[String, Color] = {
	"Hole-in-One!": Color(1.0, 1.0, 0.4),
	"Condor": Color(0.0, 0.828, 0.0, 1.0),
	"Albatross": Color(0.216, 0.259, 1.0, 1.0),
	"Eagle": Color(0.745, 0.306, 0.031, 1.0),
	"Birdie": Color(0.641, 0.489, 0.997, 1.0),
	"Parfect": Color(1.0, 0.0, 1.0),
	"Bogey": Color(1.0, 0.196, 0.27, 1.0),
	"Double Bogey": Color(0.812, 0.0, 0.112, 1.0),
	"Triple Bogey": Color(0.61, 0.0, 0.074, 1.0)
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
		ParNumber = 4
	}),
	Map.Seven: MapData.new({
		MapPath = "res://Stages/Maps/map_7.tscn",
		HoleNumber = 7,
		ParNumber = 3
	}),
	Map.Eight: MapData.new({
		MapPath = "res://Stages/Maps/map_8.tscn",
		HoleNumber = 8,
		ParNumber = 9
	}),
	Map.Nine: MapData.new({
		MapPath = "res://Stages/Maps/map_9.tscn",
		HoleNumber = 9,
		ParNumber = 5
	}),
	Map.Ten: MapData.new({
		MapPath = "res://Stages/Maps/map_10.tscn",
		HoleNumber = 10,
		ParNumber = 10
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
		Locked = true
	}),
	Skins.Basketball: SkinData.new({
		Locked = true
	}),
	Skins.Red: SkinData.new({
		Locked = true
	}),
	Skins.Heart: SkinData.new({
		Locked = true
	}),
	Skins.Godot: SkinData.new({
		Locked = true
	}),
	Skins.Snowflake: SkinData.new({
		Locked = true
	}),
	Skins.Bowlingball: SkinData.new({
		Locked = true
	}),
	Skins.Camouflage: SkinData.new({
		Locked = true
	})
}
var currentBallSkin: Skins = Skins.Default

enum Achievements { Parfect, TenParfect, ParfectThreeInRow, HoleInOne, ThreeHoleInOne, Goal, SlamDunkTime, Strike, StealthMission }
var AchievementInfo: Dictionary[Achievements, AchievementData] = {
	Achievements.Parfect: AchievementData.new({
		Title = "Parfect!",
		Description = "Get a Parfect!",
		Achieved = false
	}),
	Achievements.TenParfect: AchievementData.new({
		Title = "10 Parfects!",
		Description = "Get 10 Parfects!",
		Achieved = false,
		SkinUnlock = Skins.Snowflake
	}),
	Achievements.ParfectThreeInRow: AchievementData.new({
		Title = "Row of 3 Parfects!",
		Description = "Get 3 Parfects in a row!",
		Achieved = false,
		SkinUnlock = Skins.Red
	}),
	Achievements.HoleInOne: AchievementData.new({
		Title = "Hole in One!",
		Description = "Get a Hole in One!",
		Achieved = false,
		SkinUnlock = Skins.Heart
	}),
	Achievements.ThreeHoleInOne: AchievementData.new({
		Title = "3x Hole in One!",
		Description = "Get 3 Hole in Ones!",
		Achieved = false,
		SkinUnlock = Skins.Godot
	}),
	Achievements.Goal: AchievementData.new({
		Title = "Goooaal!",
		Description = "Score a goal!",
		Achieved = false,
		SkinUnlock = Skins.Football
	}),
	Achievements.SlamDunkTime: AchievementData.new({
		Title = "Slam Dunk!",
		Description = "Score a Basket!",
		Achieved = false,
		SkinUnlock = Skins.Basketball
	}),
	Achievements.Strike: AchievementData.new({
		Title = "Strike!",
		Description = "Hit the first pin!",
		Achieved = false,
		SkinUnlock = Skins.Bowlingball
	}),
	Achievements.StealthMission: AchievementData.new({
		Title = "Stealth Mission",
		Description = "Stay hidden for 5 seconds!",
		Achieved = false,
		SkinUnlock = Skins.Camouflage
	})
}

@warning_ignore_start("unused_signal")
signal selection_changed
signal achievement_achieved
@warning_ignore_restore("unused_signal")

func _ready() -> void:
	loadSaveFile()

func _unhandled_input(_event: InputEvent) -> void:
	if waitingForContinue and Input.is_anything_pressed():
		waitingForContinue = false
		uiManager.flashContinueLabel("stop")

		var nextMap: Map = (currentMap + 1) as Map
		if MapInfo.has(nextMap):
			changeMap(nextMap)
		else:
			print("You completed all maps!")
			get_tree().change_scene_to_file(GameManager.CREDITS)

func addStrokes(value: int = 1) -> void:
	strokes += value
	scorecard[currentMap]["strokes"] = strokes
	uiManager.updateLabels()
	if currentHole == Map.One and strokes == 1:
		var tween: Tween = create_tween()
		tween.tween_property(uiManager.infoText, "modulate:a", 0.0, 0.5)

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
		holeInOneCounter += 1
		return "Hole-in-One!"
	var diff: int = strokes - MapInfo[currentMap].ParNumber
	
	if diff != 0:
		parInARowCounter = 0
	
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
			parCounter += 1
			if parInARowCounter >= 0:
				parInARowCounter += 1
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
			return str(strokes) + " Strokes"

func holeCompleted() -> void:
	uiManager.updateScorecard()
	checkAchievements()
	saveGame()
	
	await get_tree().create_timer(3.0).timeout
	waitingForContinue = true
	uiManager.flashContinueLabel("start")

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


func completeAchievement(achievement: Achievements) -> void:
	AchievementInfo[achievement].Achieved = true
	SkinInfo[AchievementInfo[achievement].SkinUnlock].Locked = false
	achievement_achieved.emit()
	uiManager.displayAchievementText(achievement)
	SoundManager.playAchievementUnlockSound()
	saveGame()

func checkAchievements() -> void:
	if not AchievementInfo[Achievements.Parfect].Achieved and parCounter > 0:
		completeAchievement(Achievements.Parfect)
	elif not AchievementInfo[Achievements.TenParfect].Achieved and parCounter >= 10:
		completeAchievement(Achievements.TenParfect)
	
	if not AchievementInfo[Achievements.ParfectThreeInRow].Achieved and parInARowCounter >= 3:
		completeAchievement(Achievements.ParfectThreeInRow)
	
	if not AchievementInfo[Achievements.HoleInOne].Achieved and holeInOneCounter > 0:
		completeAchievement(Achievements.HoleInOne)
	elif not AchievementInfo[Achievements.ThreeHoleInOne].Achieved and holeInOneCounter >= 3:
		completeAchievement(Achievements.ThreeHoleInOne)

func resetReferences() -> void:
	uiManager = null
	mapContainer = null
	mapInspectCam = null
	mapNode = null
	tileMapLayer = null
	ballCam = null
	ball = null
	flag = null
	
	currentMap = Map.Zero

func saveGame() -> void:
	var unlockedSkins: Dictionary = {}
	for skin: Skins in SkinInfo:
		var skinName: String = Skins.keys()[skin]
		unlockedSkins[skinName] = SkinInfo[skin].Locked
	
	var unlockedAchievements: Dictionary = {}
	for achievement: Achievements in AchievementInfo:
		var achievementsName: String = Achievements.keys()[achievement]
		unlockedAchievements[achievementsName] = AchievementInfo[achievement].Achieved
	
	var saveData = {
		"currentBallSkin": currentBallSkin,
		"skinsLocked": unlockedSkins,
		"achievementsUnlocked": unlockedAchievements,
		"totalParCounterAchieved": parCounter,
		"totalHoleInOneCounterAchieved": holeInOneCounter,
		
		"masterVolume": SoundManager.masterVolume,
		"musicVolume": SoundManager.musicVolume,
		"sfxVolume": SoundManager.sfxVolume,
	}
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	
	if file:
		file.store_string(JSON.stringify(saveData))
		file.close()

func loadSaveFile() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	
	if file:
		var saveData = JSON.parse_string(file.get_as_text())
		file.close()
		
		if saveData is Dictionary:
			currentBallSkin = saveData.get("currentBallSkin", Skins.Default)
			parCounter = saveData.get("totalParCounterAchieved", 0)
			holeInOneCounter = saveData.get("totalHoleInOneCounterAchieved", 0)
			
			var savedSkins: Dictionary = saveData.get("skinsLocked", {})
			for skinName: String in savedSkins:
				if Skins.has(skinName):
					var skinEnum: Skins = Skins[skinName] as Skins
					SkinInfo[skinEnum].Locked = savedSkins[skinName]
			
			var savedAchievements: Dictionary = saveData.get("achievementsUnlocked", {})
			for achievementName: String in savedAchievements:
				if Achievements.has(achievementName):
					var achievementEnum: Achievements = Achievements[achievementName] as Achievements
					AchievementInfo[achievementEnum].Achieved = savedAchievements[achievementName]
			
			
			SoundManager.masterVolume = saveData.get("masterVolume", 1.0)
			SoundManager.musicVolume = saveData.get("musicVolume", 1.0)
			SoundManager.sfxVolume = saveData.get("sfxVolume", 1.0)
