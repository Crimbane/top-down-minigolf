class_name AchievementData
extends Resource


var Title: String = ""
var Description: String = ""
var Achieved: bool = false
var SkinUnlock: GameManager.Skins = GameManager.Skins.Default

func _init(data: Dictionary) -> void:
	for key in data:
		if key in self:
			self.set(key, data[key])
