extends Node

@export var musicPlayer: AudioStreamPlayer

@export_group("Sounds")
@export var holeInOneSound: AudioStreamPlayer
@export var condorSound: AudioStreamPlayer
@export var albatrossSound: AudioStreamPlayer
@export var eagleSound: AudioStreamPlayer
@export var birdieSound: AudioStreamPlayer
@export var parfectSound: AudioStreamPlayer
@export var bogeySound: AudioStreamPlayer
@export var doubleBogeySound: AudioStreamPlayer
@export var tripleBogeySound: AudioStreamPlayer
@export var otherStrokesSound: AudioStreamPlayer

@export var ballCollision: AudioStreamPlayer
@export var strokeLowPowerSound: AudioStreamPlayer
@export var strokeMediumPowerSound: AudioStreamPlayer
@export var strokeHighPowerSound: AudioStreamPlayer
@export var strokeSandSound: AudioStreamPlayer

@export var holeDropSound: AudioStreamPlayer
@export var buttonClickSound: AudioStreamPlayer
@export var buttonExitClickSound: AudioStreamPlayer
@export var buttonHoverSound: AudioStreamPlayer
@export var menuButtonClickSound: AudioStreamPlayer
@export var menuButtonHoverSound: AudioStreamPlayer
@export var skinButtonClickSound1: AudioStreamPlayer
@export var skinButtonClickSound2: AudioStreamPlayer
@export var skinButtonClickSound3: AudioStreamPlayer
@export var skinButtonHoverSound: AudioStreamPlayer
@export var skinEquipSound: AudioStreamPlayer
@export var achievementUnlockSound: AudioStreamPlayer
@export var achievementHoverSound: AudioStreamPlayer

@export var bumperSound: AudioStreamPlayer
@export var portalSound: AudioStreamPlayer


@export_category("Music")
@export var menuMusic: AudioStream
@export var gameMusic1: AudioStream
@export var gameMusic2: AudioStream
@export var gameMusic3: AudioStream
#@export var gameMusic4: AudioStream
@export var creditsMusic: AudioStream

var gameMusicTracks: Array[AudioStream] = []

var masterVolume: float = 0.5
var musicVolume: float = 1.0
var sfxVolume: float = 1.0

func _ready() -> void:
	musicPlayer.finished.connect(onGameMusicFinished)
	gameMusicTracks = [gameMusic1, gameMusic2, gameMusic3]#, gameMusic4]
	
	playMenuMusic()
	
	var masterBusIndex = AudioServer.get_bus_index("Master")
	var musicBusIndex = AudioServer.get_bus_index("Music")
	var sfxBusIndex = AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_db(masterBusIndex, linear_to_db(masterVolume))
	AudioServer.set_bus_volume_db(musicBusIndex, linear_to_db(musicVolume))
	AudioServer.set_bus_volume_db(sfxBusIndex, linear_to_db(sfxVolume))

func stopMusic():
	musicPlayer.stop()
	musicPlayer.stream = null

func playMenuMusic():
	if musicPlayer.stream == menuMusic:
		return
	print("Playing Menu Music")
	musicPlayer.stream = menuMusic
	musicPlayer.play()

func playCreditsMusic():
	musicPlayer.pitch_scale = 1.0
	if musicPlayer.stream == creditsMusic:
		return
	print("Playing Credits Music")
	musicPlayer.stream = creditsMusic
	musicPlayer.play()

func onGameMusicFinished() -> void:
	if musicPlayer.stream == menuMusic or musicPlayer.stream == creditsMusic:
		musicPlayer.play()
		print("Playing Menu Music")
		return
	
	playRandomTrack()

func playRandomTrack() -> void:
	var randomTrack = gameMusicTracks.pick_random()
	musicPlayer.stream = randomTrack
	musicPlayer.play()


#region Play sounds
func playHoleInOneSound() -> void:
	holeInOneSound.play()
func playCondorSound() -> void:
	condorSound.play()
func playalbatrossSound() -> void:
	albatrossSound.play()
func playeagleSound() -> void:
	eagleSound.play()
func playbirdieSound() -> void:
	birdieSound.play()
func playParfectSound() -> void:
	parfectSound.play()
func playbogeySound() -> void:
	bogeySound.play()
func playdoubleBogeySound() -> void:
	doubleBogeySound.play()
func playTripleBogeySound() -> void:
	tripleBogeySound.play()
func playOtherStrokesSound() -> void:
	otherStrokesSound.play()

func playBallCollisionSound() -> void:
	ballCollision.play()
func playStrokeLowPowerSound() -> void:
	strokeLowPowerSound.play()
func playStrokeMediumPowerSound() -> void:
	strokeMediumPowerSound.play()
func playStrokeHighPowerSound() -> void:
	strokeHighPowerSound.play()
func playStrokeSandSound() -> void:
	strokeSandSound.play()

func playHoleDropSound() -> void:
	holeDropSound.play()
func playButtonClickSound() -> void:
	buttonClickSound.play()
func playExitButtonClickSound() -> void:
	buttonExitClickSound.play()
func playButtonHoverSound() -> void:
	buttonHoverSound.play()
func playMenuButtonClickSound() -> void:
	menuButtonClickSound.play()
func playMenuButtonHoverSound() -> void:
	menuButtonHoverSound.play()
func playSkinButtonClickSound() -> void:
	var skinButtonSounds = [skinButtonClickSound1, skinButtonClickSound2, skinButtonClickSound3]
	skinButtonSounds.pick_random().play()
func playSkinButtonHoverSound() -> void:
	skinButtonHoverSound.play()
func playAchievementUnlockSound() -> void:
	achievementUnlockSound.play()
func playAchievementHoverSound() -> void:
	achievementHoverSound.play()

func playBumperSound() -> void:
	bumperSound.play()

#endregion

func updateSoundVolumeVariables(busName: String, soundValue: float) -> void:
	match busName:
		"Master":
			masterVolume = soundValue
		"Music":
			musicVolume = soundValue
		"SFX":
			sfxVolume = soundValue
