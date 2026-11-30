class_name LevelLoadResult
extends RefCounted
## Either a ready world (plus its setting and name), or a message saying what is wrong.

var world: SimWorld = null
var error: String = ""
var setting: String = ""
var level_name: String = ""


static func ok(value: SimWorld, setting_value: String, name_value: String) -> LevelLoadResult:
	var result := LevelLoadResult.new()
	result.world = value
	result.setting = setting_value
	result.level_name = name_value
	return result


static func fail(message: String) -> LevelLoadResult:
	var result := LevelLoadResult.new()
	result.error = message
	return result
