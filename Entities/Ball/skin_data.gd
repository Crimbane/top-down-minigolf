class_name SkinData
extends Resource


var Locked: bool = true

func _init(data: Dictionary) -> void:
	for key in data:
		if key in self:
			self.set(key, data[key])
