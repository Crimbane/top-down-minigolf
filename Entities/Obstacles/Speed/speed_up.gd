@tool
extends Area2D

@export var force: float = 100

enum Type { Direction, Inwards, Outwards }
@export var type: Type = Type.Direction:
	set(value):
		type = value
		if is_node_ready():
			notify_property_list_changed()
			updateShapeType()

@export_range(-180.0, 180.0, 0.1) var angle: float = 0.0:
	set(value):
		angle = value
		if is_node_ready():
			rotation_degrees = angle
@export var size: Vector2 = Vector2(50.0, 50.0):
	set(value):
		size = value
		if is_node_ready():
			updateShapeSize()
@export var radius: float = 25.0:
	set(value):
		radius = value
		if is_node_ready():
			updateShapeSize()

@onready var collisionShape: CollisionShape2D = $CollisionShape2D
@onready var sprite: Sprite2D = $DirectionTypeSprite


var applyBoost: bool = false

func _ready() -> void:
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)
	
	updateShapeType()
	updateShapeSize()

func _physics_process(_delta: float) -> void:
	if not Engine.is_editor_hint():
		if applyBoost:
			GameManager.ball.apply_central_force(Vector2.from_angle(deg_to_rad(angle - 90)) * force)
			GameManager.ball._on_collision(self)

func _on_body_entered(body: Node2D) -> void:
	if body == GameManager.ball:
		applyBoost = true

func _on_body_exited(body: Node2D) -> void:
	if body == GameManager.ball:
		applyBoost = false


func _validate_property(property: Dictionary) -> void:
	if type != Type.Direction:
		if property.name == "angle" or property.name == "size":
			property.usage = PROPERTY_USAGE_NO_EDITOR
	else:
		if property.name == "radius":
			property.usage = PROPERTY_USAGE_NO_EDITOR


func updateShapeType() -> void:
	if type == Type.Direction:
		var newShape = RectangleShape2D.new()
		newShape.size = size
		collisionShape.shape = newShape
	else:
		var newShape = CircleShape2D.new()
		newShape.radius = radius
		collisionShape.shape = newShape

func updateShapeSize() -> void:
	if type == Type.Direction:
		collisionShape.shape.size = size
		sprite.scale = Vector2((size.x) / 200, size.y / 200)
	else:
		collisionShape.shape.radius = radius
		sprite.scale = Vector2(radius / 100, radius / 100)
