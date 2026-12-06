class_name Ball
extends RigidBody2D


const MAX_POWER: float = 500
const MIN_POWER: float = 20
const MIN_LINE_WIDTH: float = 10
const LINE_WIDTH_SCALE: float = 0.05
const IMPULSE_FORCE_SCALE: float = 3

@onready var collision: CollisionShape2D = $Collision
@onready var ballCam: Camera2D = $BallCam
@onready var animationPlayer: AnimationPlayer = $AnimationPlayer
@onready var arrow: Sprite2D = $Arrow
@onready var shootingPowerLine: Line2D = $CanvasGroup/ShootingPowerLine
@onready var texture: AnimatedSprite2D = $Texture
@onready var trail: Line2D = $Texture/Trail
@onready var shaderMaterial: ShaderMaterial = texture.material

var skin: String = "default":
	set(newSkin):
		skin = newSkin
		texture.animation = skin

var arrowBounceAnimation: String = "Arrow Bounce"

var wasTeleported: bool = false
var isOnSandPit: bool = false
var isAiming: bool = false
var waitForSleep: bool = false
var completedHole: bool = false
var time: float = 0.0

var powerGradient: Gradient = Gradient.new()

func _ready() -> void:
	GameManager.ball = self
	GameManager.ballCam = ballCam
	ballCam.make_current()
	
	skin = GameManager.Skins.find_key(GameManager.currentBallSkin).to_lower()
	
	powerGradient.set_color(0, Color(1.0, 1.0, 1.0))
	powerGradient.add_point(0.5, Color(1.0, 1.0, 0.0))
	powerGradient.set_color(2, Color(1.0, 0.0, 0.0))
	
	resetShader()
	
	input_event.connect(_on_input_event)
	sleeping_state_changed.connect(_on_sleeping_changed)
	body_entered.connect(_on_collision)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _process(_delta: float) -> void:
	if isAiming:
		var mousePos = get_local_mouse_position()
		var power = clamp(Vector2.ZERO.distance_to(mousePos), MIN_POWER, MAX_POWER)
		var direction = Vector2.ZERO.direction_to(mousePos)
		
		shootingPowerLine.points = [direction * power, Vector2.ZERO]
		shootingPowerLine.width = clamp(power * LINE_WIDTH_SCALE, MIN_LINE_WIDTH, MAX_POWER * LINE_WIDTH_SCALE)
		
		
		var powerLineGradient: Gradient = shootingPowerLine.gradient
		var powerColor: Color = powerGradient.sample(remap(power, MIN_POWER, MAX_POWER, 0.0, 1.0))
		powerLineGradient.set_color(0, Color(powerColor, 0.1))
		powerLineGradient.set_color(1, Color(powerColor, 0.8))
	
	if not sleeping and shaderMaterial:
		if time < 3600.0:
			time += linear_velocity.length() / MAX_POWER / IMPULSE_FORCE_SCALE * 0.1
		else:
			time = 0.0
		shaderMaterial.set_shader_parameter("time", time)
		
		# Trail
		trail.add_point(global_position)
		if trail.points.size() > 100:
			trail.remove_point(0)
	
	if waitForSleep and sleeping:
		waitForSleep = false
		_on_mouse_entered()




func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Left Click"):
		if isAiming:
			handleShooting()
			get_viewport().set_input_as_handled()
	if event.is_action_pressed("Right Click"):
		if isAiming:
			isAiming = false
			shootingPowerLine.visible = false
			arrow.visible = true
			animationPlayer.current_animation = arrowBounceAnimation

func _on_input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event.is_action_pressed("Left Click") and not GameManager.mapInspectCam.is_current() and not completedHole:
		if not isAiming and sleeping and shaderMaterial and texture:
			isAiming = true
			shootingPowerLine.visible = true
			arrow.visible = false
			animationPlayer.current_animation = ""
			updateBallVisual(false)




func _on_sleeping_changed() -> void:
	if shaderMaterial and animationPlayer and arrow:
		if sleeping:
			if not GameManager.mapInspectCam.is_current()  and not completedHole:
				arrow.visible = true
				animationPlayer.current_animation = arrowBounceAnimation
			
			calculateShaderRolling()
			
			trail.points = []
		elif not sleeping:
			arrow.visible = false
			animationPlayer.current_animation = ""
			updateBallVisual(false)




func _on_mouse_entered() -> void:
	if GameManager.mapInspectCam.is_current() or completedHole:
		return
	
	if sleeping and not isAiming and shaderMaterial and texture:
		arrow.visible = false
		animationPlayer.current_animation = ""
		updateBallVisual(true)
	
	if not sleeping:
		waitForSleep = true

func _on_mouse_exited() -> void:
	if GameManager.mapInspectCam.is_current() or completedHole:
		return
	
	if sleeping and not isAiming and shaderMaterial and texture:
		arrow.visible = true
		animationPlayer.current_animation = arrowBounceAnimation
		updateBallVisual(false)
	
	waitForSleep = false




func _on_collision(collisionObject: Node) -> void:
	if not isOnSandPit:
		linear_damp = 0
	if collisionObject.is_in_group("Bumper"):
		collisionObject.playBounceAnimation()
		linear_velocity = linear_velocity.normalized() * collisionObject.bouncePower
	if isAiming and not collisionObject.is_in_group("Speedup"):
		isAiming = false
		shootingPowerLine.visible = false
	if not collisionObject is Area2D:
		var volumeBasedOnVelocity = remap(clamp(linear_velocity.length(), 0.1, 1500), 0.1, 1500, 0.2, 1.0)
		SoundManager.ballCollision.volume_linear = volumeBasedOnVelocity
		SoundManager.playBallCollisionSound()
	
	calculateShaderRolling()
	shaderMaterial.set_shader_parameter("direction", -linear_velocity.normalized())


func handleShooting() -> void:
	isAiming = false
	shootingPowerLine.visible = false
	
	var power = clamp(Vector2.ZERO.distance_to(get_local_mouse_position()), MIN_POWER, MAX_POWER)
	var direction = Vector2.ZERO.direction_to(get_local_mouse_position())
	
	shaderMaterial.set_shader_parameter("direction", direction)
	apply_central_impulse(-direction * power * IMPULSE_FORCE_SCALE)
	
	GameManager.addStrokes()
	
	applyShotSound(power)


func calculateShaderRolling() -> void:
	var currentDirection = shaderMaterial.get_shader_parameter("direction")
	var currentTime = shaderMaterial.get_shader_parameter("time")
	var currentOffset = shaderMaterial.get_shader_parameter("offset")
	var newOffset = currentDirection * currentTime + currentOffset
	time = 0.0
	shaderMaterial.set_shader_parameter("time", time)
	shaderMaterial.set_shader_parameter("direction", Vector2.ZERO)
	shaderMaterial.set_shader_parameter("offset", newOffset)

func updateBallVisual(hover: bool) -> void:
	if hover:
		texture.scale = Vector2(0.125, 0.125)
		shaderMaterial.set_shader_parameter("outline_size", 1.0)
		shaderMaterial.set_shader_parameter("outline_color", Color(1.0, 1.0, 1.0, 1.0))
	else:
		texture.scale = Vector2(0.1, 0.1)
		shaderMaterial.set_shader_parameter("outline_size", 0.5)
		shaderMaterial.set_shader_parameter("outline_color", Color(0.0, 0.0, 0.0, 1.0))

func resetShader() -> void:
	shaderMaterial.set_shader_parameter("outline_size", 0.5)
	shaderMaterial.set_shader_parameter("outline_color", Color(0.0, 0.0, 0.0, 1.0))
	shaderMaterial.set_shader_parameter("direction", Vector2.ZERO)
	shaderMaterial.set_shader_parameter("offset", Vector2.ZERO)
	shaderMaterial.set_shader_parameter("time", 0.0)

func applyShotSound(powerNumber) -> void:
	if isOnSandPit:
		SoundManager.playStrokeSandSound()
		return
	
	var a = powerNumber - MIN_POWER
	var intervalNumber = MAX_POWER - MIN_POWER
	var powerPercentage = a / intervalNumber * 100
	
	if powerPercentage <= 40:
		SoundManager.playStrokeLowPowerSound()
	elif powerPercentage <= 70:
		SoundManager.playStrokeMediumPowerSound()
	else:
		SoundManager.playStrokeHighPowerSound()
	
	print(powerPercentage)
