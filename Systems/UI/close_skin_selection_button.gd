extends Button


@onready var skinSelectionMenu: Control = %SkinSelectionMenu

func _ready() -> void:
	pressed.connect(_on_button_pressed)

func _on_button_pressed() -> void:
	skinSelectionMenu.visible = false
