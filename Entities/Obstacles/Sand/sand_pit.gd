extends Area2D


@export var dampingPower: float = 3

func _ready() -> void:
	var curve = $Path2D.curve
	var polygon = curve.get_baked_points()
	
	$Polygon2D.polygon = polygon
	$Polygon2D/Outline.points = polygon
	$Polygon2D/Shadow.points = polygon
	
	$CollisionPolygon2D.polygon = polygon
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body == GameManager.ball:
		GameManager.ball.isOnSandPit = true
		GameManager.ball.linear_damp = dampingPower

func _on_body_exited(body: Node2D) -> void:
	if body == GameManager.ball:
		GameManager.ball.isOnSandPit = false
		GameManager.ball.linear_damp = 0
