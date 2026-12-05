extends Node

@export var musicPlayer: AudioStreamPlayer

@export_group("Sounds")
@export var holeInOneSound: AudioStreamPlayer2D
@export var condorSound: AudioStreamPlayer2D
@export var albatrossSound: AudioStreamPlayer2D
@export var eagleSound: AudioStreamPlayer2D
@export var birdieSound: AudioStreamPlayer2D
@export var parfectSound: AudioStreamPlayer2D
@export var bogeySound: AudioStreamPlayer2D
@export var doubleBogeySound: AudioStreamPlayer2D
@export var tripleBogeySound: AudioStreamPlayer2D
@export var strokeLowPowerSound: AudioStreamPlayer2D
@export var strokeMediumPowerSound: AudioStreamPlayer2D
@export var strokeHighPowerSound: AudioStreamPlayer2D
@export var strokeSandSound: AudioStreamPlayer2D
@export var holeRollingSound: AudioStreamPlayer2D
@export var buttonClickSound: AudioStreamPlayer2D
@export var buttonHoverSound: AudioStreamPlayer2D


@export_category("Music")
@export var menuMusic: AudioStream
@export var gameMusic1: AudioStream
@export var gameMusic2: AudioStream
@export var gameMusic3: AudioStream
#@export var gameMusic4: AudioStream
@export var creditsMusic: AudioStream

var gameMusicTracks: Array[AudioStream] = []

var masterVolume: float = 1.0
var musicVolume: float = 0.0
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
func playStrokeLowPowerSound() -> void:
	strokeLowPowerSound.play()
func playStrokeMediumPowerSound() -> void:
	strokeMediumPowerSound.play()
func playStrokeHighPowerSound() -> void:
	strokeHighPowerSound.play()
func playStrokeSandSound() -> void:
	strokeSandSound.play()
func playHoleRollingSound() -> void:
	holeRollingSound.play()
func playButtonClickSound() -> void:
	buttonClickSound.play()
func playButtonHoverSound() -> void:
	buttonHoverSound.play()


func updateSoundVolumeVariables(busName: String, soundValue: float) -> void:
	match busName:
		"Master":
			masterVolume = soundValue
		"Music":
			musicVolume = soundValue
		"SFX":
			sfxVolume = soundValue
