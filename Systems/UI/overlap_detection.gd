extends Area2D


var parent: Control

func _ready() -> void:
	parent = get_parent()
	
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("Flag"):
		parent.modulate.a = 0.5

func _on_area_exited(area: Area2D) -> void:
	if area.is_in_group("Flag"):
		parent.modulate.a = 1.0
