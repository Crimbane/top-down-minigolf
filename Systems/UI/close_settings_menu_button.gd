extends Button


@onready var escapeMenu: Control = %EscapeMenu

func _ready() -> void:
	pressed.connect(_on_button_pressed)

func _on_button_pressed() -> void:
	escapeMenu.visible = false
